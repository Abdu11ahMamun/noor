import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/l10n/strings_bn.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/repositories/words_repository.dart';
import 'package:noor/core/router/app_router.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/flashcard/flashcard_screen.dart';
import 'package:noor/features/home/home_provider.dart';
import 'package:noor/features/quiz/quiz_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());

    // A word ALREADY learned before this session starts — its occurrence
    // count is what "coverage before" must reflect.
    final priorId = await db.into(db.words).insert(
          WordsCompanion.insert(
            arabic: 'ا',
            transliteration: 'prior',
            banglaMeaning: 'পূর্বের',
            englishMeaning: 'prior',
            wordType: 'বিশেষ্য',
            occurrenceCount: 1000,
            dayNumber: 0,
            orderInDay: 1,
          ),
        );
    await ReviewsRepository(db)
        .recordInitialLearning('w:$priorId', InitialConfidence.okay);

    // Day 1's own words — THIS session's content. Deliberately a large
    // occurrenceCount so if "before" were ever wrongly recomputed AFTER
    // these get learned, the test would clearly catch the drift.
    await db.batch((b) {
      b.insertAll(db.words, [
        WordsCompanion.insert(
          arabic: 'ب',
          transliteration: 'day1a',
          banglaMeaning: 'দিন১ক',
          englishMeaning: 'day1a',
          wordType: 'বিশেষ্য',
          occurrenceCount: 5000,
          dayNumber: 1,
          orderInDay: 1,
        ),
      ]);
    });
  });

  tearDown(() => db.close());

  testWidgets(
      'coverageBeforeSession forwarded to QuizScreen matches the REAL '
      'pre-session coverage% — not a value recomputed after this '
      "session's own word was already learned", (tester) async {
    // The genuine "before" value: only the prior word counts.
    final wordsRepo = WordsRepository(db);
    final reviewsRepo = ReviewsRepository(db);
    final learnedBefore = await reviewsRepo.getLearnedOccurrenceSum(wordsRepo);
    final expectedCoverageBefore =
        (learnedBefore / totalCorpusOccurrences) * 100;
    expect(learnedBefore, 1000, reason: 'sanity check on the seed data');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: FlashcardScreen(day: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Drive the day's one word through all 5 stages, so its own
    // occurrence count (5000) becomes newly "learned" by the time the
    // completion button is tapped — this is exactly the state change
    // that a buggy "recompute at navigation time" implementation would
    // wrongly fold into "before."
    await tester.tap(find.text(S.seeWord));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.seeInAyah));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.sayInOwnWords));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.understood));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.easy));
    await tester.pumpAndSettle();

    // Confirms this session's own word really did get recorded — so the
    // repository's CURRENT state now differs from the "before" snapshot.
    final learnedNow = await reviewsRepo.getLearnedOccurrenceSum(wordsRepo);
    expect(learnedNow, 1000 + 5000,
        reason: "this session's word must already be learned by now");

    await tester.tap(find.text(S.continueToQuiz));
    await tester.pumpAndSettle();

    final quizScreen = tester.widget<QuizScreen>(find.byType(QuizScreen));
    expect(quizScreen.coverageBeforeSession, expectedCoverageBefore,
        reason: 'must be the snapshot captured in initState, before this '
            "session's word was recorded — not learnedNow's inflated value");
  });
  testWidgets(
      'every stage + the completion screen render without error in dark theme',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const FlashcardScreen(day: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text(S.seeWord));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.seeInAyah));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text(S.sayInOwnWords));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.understood));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text(S.easy));
    await tester.pumpAndSettle();
    expect(find.text(S.continueToQuiz), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
