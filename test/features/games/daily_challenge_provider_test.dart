import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/repositories/words_repository.dart';
import 'package:noor/features/games/daily_challenge_provider.dart';
import 'package:noor/features/quiz/quiz_provider.dart' show QuizQuestionType;

WordsCompanion _word(int i) {
  return WordsCompanion.insert(
    arabic: 'আরবি$i',
    transliteration: 't$i',
    banglaMeaning: 'অর্থ$i',
    englishMeaning: 'e$i',
    root: const Value(null),
    wordType: 'বিশেষ্য',
    occurrenceCount: 10,
    dayNumber: 1,
    orderInDay: i,
  );
}

void main() {
  late AppDatabase db;
  late WordsRepository wordsRepo;
  late ReviewsRepository reviewsRepo;

  final date = DateTime(2026, 8, 21);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    wordsRepo = WordsRepository(db);
    reviewsRepo = ReviewsRepository(db);
  });

  tearDown(() => db.close());

  Future<void> seedLearned(int count) async {
    await db.batch((b) {
      b.insertAll(db.words, [for (var i = 1; i <= count; i++) _word(i)]);
    });
    for (final w in await wordsRepo.getAllWords()) {
      await reviewsRepo.recordInitialLearning(
          'w:${w.id}', InitialConfidence.okay);
    }
  }

  DailyChallengeNotifier makeNotifier({int seed = 1}) {
    return DailyChallengeNotifier(
      wordsRepository: wordsRepo,
      reviewsRepository: reviewsRepo,
      date: date,
      random: Random(seed),
    );
  }

  Future<DailyChallengeState> ready(DailyChallengeNotifier n) async {
    while (n.state.loading) {
      await Future<void>.delayed(Duration.zero);
    }
    return n.state;
  }

  test('reuses the shared question-generation logic: 4 options each, '
      'target always present, types alternate', () async {
    await seedLearned(4);
    final n = makeNotifier();
    final state = await ready(n);

    expect(state.questions, hasLength(4));
    for (final q in state.questions) {
      expect(q.options, hasLength(4));
      expect(q.options.where((o) => o.id == q.word.id), hasLength(1));
    }
    expect(state.questions[0].type, QuizQuestionType.meaningRecognition);
    expect(state.questions[1].type, QuizQuestionType.wordRecognition);
  });

  test('fewer than 4 learned words → a valid smaller quiz, not a crash',
      () async {
    await seedLearned(2);
    final n = makeNotifier();
    final state = await ready(n);

    expect(state.questions, hasLength(2));
  });

  test('zero learned words → empty question set, not a crash', () async {
    final n = makeNotifier();
    final state = await ready(n);

    expect(state.questions, isEmpty);
    expect(state.loading, isFalse);
  });

  test(
      'submit() never calls recordReviewAnswer — the reviews table is '
      'completely unchanged by answering', () async {
    await seedLearned(4);
    final beforeRows = await db.select(db.reviews).get();
    final beforeSnapshot = {
      for (final r in beforeRows) r.wordRef: (r.bucket, r.nextDueAt),
    };

    final n = makeNotifier();
    await ready(n);

    // Answer every question (mix of right/wrong doesn't matter here).
    for (var i = 0; i < n.state.questions.length; i++) {
      n.setConfidence(true);
      n.selectOption(0);
      n.submit();
      if (i < n.state.questions.length - 1) n.next();
    }

    final afterRows = await db.select(db.reviews).get();
    expect(afterRows, hasLength(beforeRows.length),
        reason: 'no new review rows should appear');
    final afterSnapshot = {
      for (final r in afterRows) r.wordRef: (r.bucket, r.nextDueAt),
    };
    expect(afterSnapshot, beforeSnapshot,
        reason: 'no existing review bucket/nextDueAt should change');
  });

  test('completing all questions sets finished with accurate counts',
      () async {
    await seedLearned(3);
    final n = makeNotifier();
    await ready(n);

    for (var i = 0; i < n.state.questions.length; i++) {
      final q = n.state.questions[i];
      final correctIndex = q.options.indexWhere((o) => o.id == q.word.id);
      n.setConfidence(true);
      n.selectOption(correctIndex); // always answer correctly
      n.submit();
      if (i < n.state.questions.length - 1) n.next();
    }
    n.next(); // finishes on the last question

    expect(n.state.finished, isTrue);
    expect(n.state.correctCount, 3);
    expect(n.state.totalAnswered, 3);
  });
}
