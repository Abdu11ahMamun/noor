import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/repositories/words_repository.dart';
import 'package:noor/features/quiz/quiz_provider.dart';

WordsCompanion _word(String arabic, String meaning, int order) {
  return WordsCompanion.insert(
    arabic: arabic,
    transliteration: 't$order',
    banglaMeaning: meaning,
    englishMeaning: 'e$order',
    root: const Value(null),
    wordType: 'বিশেষ্য',
    occurrenceCount: 100,
    dayNumber: 1,
    orderInDay: order,
    hookFactBn: const Value('হুক'),
  );
}

void main() {
  late AppDatabase db;
  late WordsRepository wordsRepo;
  late ReviewsRepository reviewsRepo;
  late List<Word> allWords;

  final now = DateTime(2026, 7, 15, 10);

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    wordsRepo = WordsRepository(db);
    reviewsRepo = ReviewsRepository(db);
    await db.batch((b) {
      b.insertAll(db.words, [
        for (var i = 1; i <= 8; i++) _word('আরবি$i', 'অর্থ$i', i),
      ]);
    });
    allWords = await wordsRepo.getAllWords();
  });

  tearDown(() => db.close());

  QuizNotifier makeNotifier(List<Word> quizWords, {int seed = 42}) {
    return QuizNotifier(
      wordsRepository: wordsRepo,
      reviewsRepository: reviewsRepo,
      quizWords: quizWords,
      random: Random(seed),
    );
  }

  Future<QuizState> ready(QuizNotifier n) async {
    while (n.state.loading) {
      await Future<void>.delayed(Duration.zero);
    }
    return n.state;
  }

  group('question building', () {
    test('one question per quiz word, 4 options, target always present',
        () async {
      final n = makeNotifier(allWords.take(5).toList());
      final state = await ready(n);
      expect(state.questions, hasLength(5));
      for (final q in state.questions) {
        expect(q.options, hasLength(4));
        expect(q.options.where((o) => o.id == q.word.id), hasLength(1));
        expect(q.options.map((o) => o.id).toSet(), hasLength(4),
            reason: 'no duplicate options');
      }
    });

    test('types alternate by position', () async {
      final n = makeNotifier(allWords.take(4).toList());
      final state = await ready(n);
      expect(state.questions[0].type, QuizQuestionType.meaningRecognition);
      expect(state.questions[1].type, QuizQuestionType.wordRecognition);
      expect(state.questions[2].type, QuizQuestionType.meaningRecognition);
      expect(state.questions[3].type, QuizQuestionType.wordRecognition);
    });

    test('a reappearing word never gets the same type twice in a row',
        () async {
      final w = allWords.first;
      // Positions 0 and 2 would both default to meaningRecognition.
      final n = makeNotifier([w, allWords[1], w]);
      final state = await ready(n);
      expect(state.questions[0].type, QuizQuestionType.meaningRecognition);
      expect(state.questions[2].type, QuizQuestionType.wordRecognition,
          reason: 'same word at another even index must flip type');
    });

    test('distractors prefer previously-seen words', () async {
      // Mark words 2, 3, 4 as seen; 5–8 stay unseen.
      for (final w in allWords.sublist(1, 4)) {
        await reviewsRepo.recordInitialLearning(
          'w:${w.id}',
          InitialConfidence.okay,
          now: now,
        );
      }
      final target = allWords.first;
      final seenIds = allWords.sublist(1, 4).map((w) => w.id).toSet();

      final n = makeNotifier([target]);
      final state = await ready(n);
      final distractors = state.questions.single.options
          .where((o) => o.id != target.id)
          .toList();
      expect(distractors, hasLength(3));
      expect(distractors.every((d) => seenIds.contains(d.id)), isTrue,
          reason: '3 seen candidates exist, so all distractors must be seen');
    });

    test('falls back to unseen words when not enough seen ones', () async {
      final target = allWords.first;
      final n = makeNotifier([target]); // nothing seen at all
      final state = await ready(n);
      expect(state.questions.single.options, hasLength(4));
    });
  });

  group('confidence gate', () {
    test('submit is a no-op until confidence and option are set', () async {
      final n = makeNotifier(allWords.take(1).toList());
      await ready(n);

      await n.submit(); // nothing set
      expect(n.state.answered, isFalse);
      expect(n.state.totalAnswered, 0);

      n.selectOption(0); // option but no confidence
      await n.submit();
      expect(n.state.answered, isFalse);

      n.setConfidence(true);
      await n.submit();
      expect(n.state.answered, isTrue);
      expect(n.state.totalAnswered, 1);
    });
  });

  group('answer recording', () {
    test('correct + confident → good (bucket +1)', () async {
      final w = allWords.first;
      await reviewsRepo.recordInitialLearning('w:${w.id}',
          InitialConfidence.okay, now: now); // bucket 2

      final n = makeNotifier([w]);
      final state = await ready(n);
      final correctIndex = state.questions.single.options
          .indexWhere((o) => o.id == w.id);

      n.setConfidence(true);
      n.selectOption(correctIndex);
      await n.submit();

      final review = await reviewsRepo.getReview('w:${w.id}');
      expect(review!.bucket, 3);
      expect(n.state.correctCount, 1);
      expect(n.state.lastCorrect, isTrue);
    });

    test('correct + not confident → advance capped at +1', () async {
      final w = allWords.first;
      await reviewsRepo.recordInitialLearning('w:${w.id}',
          InitialConfidence.easy, now: now); // bucket 3

      final n = makeNotifier([w]);
      final state = await ready(n);
      final correctIndex = state.questions.single.options
          .indexWhere((o) => o.id == w.id);

      n.setConfidence(false);
      n.selectOption(correctIndex);
      await n.submit();

      final review = await reviewsRepo.getReview('w:${w.id}');
      expect(review!.bucket, 4, reason: 'good is +1 whether confident or not');
    });

    test('wrong → again (bucket 1, lapse)', () async {
      final w = allWords.first;
      await reviewsRepo.recordInitialLearning('w:${w.id}',
          InitialConfidence.easy, now: now); // bucket 3

      final n = makeNotifier([w]);
      final state = await ready(n);
      final wrongIndex = state.questions.single.options
          .indexWhere((o) => o.id != w.id);

      n.setConfidence(true);
      n.selectOption(wrongIndex);
      await n.submit();

      final review = await reviewsRepo.getReview('w:${w.id}');
      expect(review!.bucket, 1);
      expect(review.totalLapses, 1);
      expect(n.state.lastCorrect, isFalse);
      expect(n.state.correctCount, 0);
      expect(n.state.totalAnswered, 1);
    });
  });

  group('flow', () {
    test('next() advances, resets per-question state, then finishes',
        () async {
      final words = allWords.take(2).toList();
      final n = makeNotifier(words);
      var state = await ready(n);

      n.setConfidence(true);
      n.selectOption(
          state.questions[0].options.indexWhere((o) => o.id == words[0].id));
      await n.submit();
      n.next();

      state = n.state;
      expect(state.currentIndex, 1);
      expect(state.isConfident, isNull);
      expect(state.selectedOption, isNull);
      expect(state.answered, isFalse);

      n.setConfidence(false);
      n.selectOption(
          state.questions[1].options.indexWhere((o) => o.id == words[1].id));
      await n.submit();
      n.next();

      expect(n.state.finished, isTrue);
      expect(n.state.correctCount, 2);
      expect(n.state.totalAnswered, 2);
    });
  });
}
