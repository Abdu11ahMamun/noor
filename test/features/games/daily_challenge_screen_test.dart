import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/l10n/strings_bn.dart';
import 'package:noor/core/repositories/daily_puzzle_repository.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/repositories/words_repository.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/utils/bn_digits.dart';
import 'package:noor/features/games/daily_challenge_provider.dart';
import 'package:noor/features/games/daily_challenge_screen.dart';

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

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<void> seedLearned(int count) async {
    await db.batch((b) {
      b.insertAll(db.words, [for (var i = 1; i <= count; i++) _word(i)]);
    });
    final all = await WordsRepository(db).getAllWords();
    final reviewsRepo = ReviewsRepository(db);
    for (final w in all) {
      await reviewsRepo.recordInitialLearning(
          'w:${w.id}', InitialConfidence.okay);
    }
  }

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const DailyChallengeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  ProviderContainer containerOf(WidgetTester tester) {
    final element = tester.element(find.byType(DailyChallengeScreen));
    return ProviderScope.containerOf(element);
  }

  /// Drives the flow to completion by always answering correctly, then
  /// taps the finish button. Returns the reviews-table row snapshot taken
  /// right before any answering starts, for before/after comparison.
  Future<Map<String, (int, DateTime)>> answerAllCorrectlyAndFinish(
    WidgetTester tester,
  ) async {
    final beforeRows = await db.select(db.reviews).get();
    final before = {
      for (final r in beforeRows) r.wordRef: (r.bucket, r.nextDueAt),
    };

    final container = containerOf(tester);
    var state = container.read(dailyChallengeProvider);
    final totalQuestions = state.questions.length;

    for (var i = 0; i < totalQuestions; i++) {
      state = container.read(dailyChallengeProvider);
      final question = state.currentQuestion!;
      final correctId = question.word.id;

      await tester.tap(find.byKey(const ValueKey('confidence_yes')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('option_$correctId')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('submit')));
      await tester.pumpAndSettle();

      if (i < totalQuestions - 1) {
        await tester.tap(find.byKey(const ValueKey('next')));
        await tester.pumpAndSettle();
      }
    }
    // Last question's "next" tap finishes the set instead of advancing.
    await tester.tap(find.byKey(const ValueKey('next')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('daily_challenge_finish')));
    await tester.pumpAndSettle();

    return before;
  }

  testWidgets('already-completed-today shows the real streak number',
      (tester) async {
    await seedLearned(4);
    await DailyPuzzleRepository(db)
        .completeToday(correctCount: 3, totalCount: 4, now: DateTime.now());

    await pumpScreen(tester);

    expect(
      find.textContaining(
        '${S.dailyChallengeCompletedToday}${toBn(1)}${S.dailyChallengeStreakSuffix}',
      ),
      findsOneWidget,
    );
    // No question UI, no replay — it's daily, not infinitely repeatable.
    expect(find.byKey(const ValueKey('submit')), findsNothing);
  });

  testWidgets('0 learned words → warm empty-state message, no crash',
      (tester) async {
    await pumpScreen(tester);

    expect(find.text(S.notEnoughWordsHint), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'answering all questions calls completeToday with accurate counts',
      (tester) async {
    await seedLearned(2);
    await pumpScreen(tester);

    await answerAllCorrectlyAndFinish(tester);

    final repo = DailyPuzzleRepository(db);
    expect(await repo.isTodayCompleted(), isTrue);
    expect(await repo.getPuzzleStreak(), 1);
    expect(
      find.textContaining(
        '${S.dailyChallengeNewStreakPrefix}${toBn(1)}'
        '${S.dailyChallengeNewStreakSuffix}',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
      'completing the daily challenge does NOT alter any existing '
      "review's bucket or next_due_at — no SRS mutation", (tester) async {
    await seedLearned(2);
    await pumpScreen(tester);

    final before = await answerAllCorrectlyAndFinish(tester);

    final afterRows = await db.select(db.reviews).get();
    final after = {
      for (final r in afterRows) r.wordRef: (r.bucket, r.nextDueAt),
    };

    expect(afterRows, hasLength(before.length),
        reason: 'no new review rows should appear from the daily challenge');
    expect(after, before,
        reason: 'no existing review bucket/nextDueAt should change — Daily '
            'Challenge must never call recordReviewAnswer');
  });

  testWidgets('renders without error in dark theme', (tester) async {
    await seedLearned(4);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          home: const DailyChallengeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
