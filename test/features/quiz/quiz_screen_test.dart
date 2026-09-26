import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/l10n/strings_bn.dart';
import 'package:noor/core/repositories/badges_repository.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/router/app_router.dart';
import 'package:noor/core/utils/bn_digits.dart';
import 'package:noor/features/quiz/quiz_screen.dart';
import 'package:noor/features/session/session_complete_screen.dart';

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
  late ReviewsRepository reviewsRepo;
  late List<Word> allWords;
  late List<Word> quizWords;

  final learnedAt = DateTime(2026, 7, 15, 9);

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    reviewsRepo = ReviewsRepository(db);
    await db.batch((b) {
      b.insertAll(db.words, [
        for (var i = 1; i <= 8; i++) _word('আরবি$i', 'অর্থ$i', i),
      ]);
    });
    allWords = await db.select(db.words).get();
    quizWords = allWords.take(5).toList();

    // Simulate the flashcard flow: the 5 quiz words were just learned at
    // মোটামুটি → bucket 2.
    for (final w in quizWords) {
      await reviewsRepo.recordInitialLearning(
        'w:${w.id}',
        InitialConfidence.okay,
        now: learnedAt,
      );
    }
  });

  tearDown(() => db.close());

  Future<void> pumpQuiz(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          // Needed even for the base quiz flow now: the last question's
          // "next" tap navigates to AppRoutes.sessionComplete (TRACKER —
          // Session Complete is its own screen, no longer rendered inline).
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: QuizScreen(
            quizWords: quizWords,
            flashcardElapsedSeconds: 300,
            coverageBeforeSession: 10.0,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> answer(
    WidgetTester tester, {
    required Word target,
    required bool confident,
    required bool correctly,
  }) async {
    await tester.tap(find.byKey(
        ValueKey(confident ? 'confidence_yes' : 'confidence_no')));
    await tester.pump();

    final int optionWordId;
    if (correctly) {
      optionWordId = target.id;
    } else {
      // Find any rendered option that is not the target.
      final wrong = allWords.firstWhere(
        (w) =>
            w.id != target.id &&
            tester.any(find.byKey(ValueKey('option_${w.id}'))),
      );
      optionWordId = wrong.id;
    }
    await tester.tap(find.byKey(ValueKey('option_$optionWordId')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('next')));
    await tester.pumpAndSettle();
  }

  testWidgets(
      'full 5-question run-through writes the expected SRS bucket states',
      (tester) async {
    await pumpQuiz(tester);

    // Q1 correct + confident        → bucket 2 → 3
    // Q2 correct + NOT confident    → +1 → 3 (good, cap irrelevant)
    // Q3 wrong  + confident         → bucket 1, lapse
    // Q4 correct + confident        → 2 → 3
    // Q5 correct + confident        → 2 → 3
    await answer(tester, target: quizWords[0], confident: true, correctly: true);
    await answer(tester,
        target: quizWords[1], confident: false, correctly: true);
    await answer(tester,
        target: quizWords[2], confident: true, correctly: false);
    await answer(tester, target: quizWords[3], confident: true, correctly: true);
    await answer(tester, target: quizWords[4], confident: true, correctly: true);

    // The last question's "next" tap navigated to the real Session
    // Complete screen (no longer rendered inline) — positive framing
    // only, keyed off newLearned (quizWords.length), not correctCount.
    expect(find.byType(SessionCompleteScreen), findsOneWidget);
    expect(find.text(S.todayAchievement), findsOneWidget);
    expect(find.text('${toBn(5)}${S.wordsStrengthened}'), findsOneWidget);
    expect(find.text('${toBn(5)}${S.newSprouts}'), findsOneWidget);

    Future<Review> review(Word w) async =>
        (await reviewsRepo.getReview('w:${w.id}'))!;

    expect((await review(quizWords[0])).bucket, 3);
    expect((await review(quizWords[1])).bucket, 3);

    final lapsed = await review(quizWords[2]);
    expect(lapsed.bucket, 1);
    expect(lapsed.totalLapses, 1);

    expect((await review(quizWords[3])).bucket, 3);
    expect((await review(quizWords[4])).bucket, 3);

    // Every quiz word got exactly one quiz answer on top of its initial
    // learning record.
    for (final w in quizWords) {
      expect((await review(w)).totalReviews, 2);
    }
  });

  testWidgets('options stay locked until a confidence chip is tapped',
      (tester) async {
    await pumpQuiz(tester);

    final firstOption =
        find.byKey(ValueKey('option_${quizWords[0].id}'));
    // Any option button will do — all are disabled pre-confidence.
    final anyOption = tester
        .widgetList<TextButton>(find.byWidgetPredicate((w) =>
            w is TextButton &&
            (w.key?.toString().contains('option_') ?? false)))
        .toList();
    expect(anyOption.every((b) => b.onPressed == null), isTrue,
        reason: 'options must be locked before the confidence tap');

    await tester.tap(find.byKey(const ValueKey('confidence_yes')));
    await tester.pump();

    final unlocked = tester
        .widgetList<TextButton>(find.byWidgetPredicate((w) =>
            w is TextButton &&
            (w.key?.toString().contains('option_') ?? false)))
        .toList();
    expect(unlocked.every((b) => b.onPressed != null), isTrue);

    // Submit still disabled until an option is chosen.
    expect(
        tester
            .widget<ElevatedButton>(find.byKey(const ValueKey('submit')))
            .onPressed,
        isNull);

    if (tester.any(firstOption)) {
      await tester.tap(firstOption);
      await tester.pump();
      expect(
          tester
              .widget<ElevatedButton>(find.byKey(const ValueKey('submit')))
              .onPressed,
          isNotNull);
    }
  });

  group('badge ceremony on session completion (TRACKER Sprint 5.2)', () {
    Future<void> pumpQuizWithRouter(WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            onGenerateRoute: AppRouter.onGenerateRoute,
            home: QuizScreen(
              quizWords: quizWords,
              flashcardElapsedSeconds: 300,
              coverageBeforeSession: 10.0,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> answerAllCorrectly(WidgetTester tester) async {
      for (final word in quizWords) {
        await answer(tester, target: word, confident: true, correctly: true);
      }
    }

    testWidgets(
        'completing a session that crosses the first_sprout threshold '
        'shows the ceremony dialog with the correct badge title',
        (tester) async {
      await pumpQuizWithRouter(tester);
      // The last question's "next" tap (inside answer()) navigates to
      // Session Complete; that screen's own trailing pumpAndSettle()
      // (inside answer() too) waits out the WHOLE reveal sequence,
      // including the badge ceremony's automatic post-settle trigger —
      // no separate "finish" button exists to tap anymore.
      await answerAllCorrectly(tester);

      // 5 words already bucket >= 2 from setUp → first_sprout is newly
      // eligible the moment this session's checkAndAwardEligibleBadges
      // runs, since the badges table starts empty each test.
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('প্রথম চারা'), findsOneWidget);
    });

    testWidgets(
        'completing a session that crosses no NEW threshold shows no '
        'dialog (first_sprout already earned beforehand)', (tester) async {
      await BadgesRepository(db).awardBadge('first_sprout');

      await pumpQuizWithRouter(tester);
      await answerAllCorrectly(tester);

      expect(find.byType(AlertDialog), findsNothing);
    });
  });
}
