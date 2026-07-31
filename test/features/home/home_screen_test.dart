import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/l10n/strings_bn.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/repositories/sessions_repository.dart';
import 'package:noor/core/router/app_router.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/flashcard/flashcard_screen.dart';
import 'package:noor/features/home/home_screen.dart';

void main() {
  late AppDatabase db;

  final now = DateTime.now();
  DateTime daysAgo(int n) => DateTime(now.year, now.month, now.day - n, 9);

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());

    await db.batch((b) {
      b.insertAll(db.words, [
        WordsCompanion.insert(
          arabic: 'اللَّه',
          transliteration: 'Allah',
          banglaMeaning: 'আল্লাহ',
          englishMeaning: 'Allah',
          wordType: 'বিশেষ্য',
          occurrenceCount: 2550,
          dayNumber: 1,
          orderInDay: 1,
        ),
        WordsCompanion.insert(
          arabic: 'رَبّ',
          transliteration: 'Rabb',
          banglaMeaning: 'প্রতিপালক',
          englishMeaning: 'Lord',
          wordType: 'বিশেষ্য',
          occurrenceCount: 971,
          dayNumber: 1,
          orderInDay: 2,
        ),
      ]);
    });

    final wordsRepo = (await db.select(db.words).get());
    final reviewsRepo = ReviewsRepository(db);
    // Both learned (bucket >= 2): 2550 + 971 = 3521 occurrences.
    await reviewsRepo.recordInitialLearning(
        'w:${wordsRepo[0].id}', InitialConfidence.okay,
        now: now);
    await reviewsRepo.recordInitialLearning(
        'w:${wordsRepo[1].id}', InitialConfidence.easy,
        now: now);

    final sessionsRepo = SessionsRepository(db);
    for (final day in [1, 0]) {
      await sessionsRepo.logSession(
        date: daysAgo(day),
        newLearned: 2,
        reviewsDone: 0,
        quizCorrect: 0,
        quizTotal: 0,
        secondsSpent: 60,
      );
    }
  });

  tearDown(() => db.close());

  Future<void> pumpHome(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          home: const HomeScreen(),
        ),
      ),
    );
  }

  testWidgets(
      'shows the zero-value card immediately (no spinner), then the '
      'real streak/coverage text once data resolves', (tester) async {
    await pumpHome(tester);

    // Loading state: zero values, no CircularProgressIndicator.
    expect(find.text('ধারাবাহিকতা: ০ দিন'), findsOneWidget);
    expect(find.text('০%'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.pumpAndSettle();

    // 2-day streak (yesterday + today).
    expect(find.text('ধারাবাহিকতা: ২ দিন'), findsOneWidget);

    // Coverage: 3521 / 77430 * 100 ≈ 4.5% → rounds to ৫%.
    expect(find.text('৫%'), findsOneWidget);

    // Caption shows the comma-formatted Bengali occurrence sum.
    expect(find.textContaining('৩,৫২১'), findsOneWidget);
  });

  testWidgets('greeting and settings gear render', (tester) async {
    await pumpHome(tester);
    expect(find.textContaining('আসসালামু আলাইকুম'), findsOneWidget);
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
    expect(find.byIcon(Icons.local_fire_department), findsOneWidget);
  });

  testWidgets('renders without error in dark theme', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ধারাবাহিকতা: ২ দিন'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group("Today's Lesson card", () {
    testWidgets(
        'day 1 unattempted → shows the শুরু করি button, which navigates '
        'to FlashcardScreen', (tester) async {
      final freshDb = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(freshDb.close);
      await freshDb.batch((b) {
        b.insertAll(freshDb.words, [
          WordsCompanion.insert(
            arabic: 'ا',
            transliteration: 'w1',
            banglaMeaning: 'অর্থ১',
            englishMeaning: 'w1',
            wordType: 'বিশেষ্য',
            occurrenceCount: 10,
            dayNumber: 1,
            orderInDay: 1,
          ),
        ]);
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(freshDb)],
          child: MaterialApp(
            theme: AppTheme.light(),
            onGenerateRoute: AppRouter.onGenerateRoute,
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(S.startCta), findsOneWidget);
      expect(find.text(S.todayLessonDone), findsNothing);

      await tester.tap(find.text(S.startCta));
      await tester.pumpAndSettle();

      expect(find.byType(FlashcardScreen), findsOneWidget);
    });

    testWidgets(
        'a session logged today → shows the done state, no button — '
        'even with day 1 words still unattempted', (tester) async {
      final freshDb = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(freshDb.close);
      await freshDb.batch((b) {
        b.insertAll(freshDb.words, [
          WordsCompanion.insert(
            arabic: 'ا',
            transliteration: 'w1',
            banglaMeaning: 'অর্থ১',
            englishMeaning: 'w1',
            wordType: 'বিশেষ্য',
            occurrenceCount: 10,
            dayNumber: 1,
            orderInDay: 1,
          ),
        ]);
      });
      // Done-for-today is a calendar-day session log, not content
      // completion — deliberately no reviews recorded for the word above.
      await SessionsRepository(freshDb).logSession(
        date: DateTime.now(),
        newLearned: 1,
        reviewsDone: 0,
        quizCorrect: 0,
        quizTotal: 0,
        secondsSpent: 90,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(freshDb)],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(S.todayLessonDone), findsOneWidget);
      expect(find.text(S.startCta), findsNothing);
      expect(find.byType(ElevatedButton), findsNothing);
    });

    testWidgets('no session row at all → shows the button, not done',
        (tester) async {
      // Deliberately NOT using the shared `db`/pumpHome — its setUp logs
      // a session for today (for the streak tests above), which would
      // itself trigger the done state and defeat the point of this case.
      // Confirms the gap this chunk flags in TRACKER.md: with nothing
      // ever calling logSession() in the real app yet, the done state
      // literally cannot trigger until the flashcard-completion screen
      // (Sprint 1.2) starts logging sessions.
      final freshDb = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(freshDb.close);
      await freshDb.batch((b) {
        b.insertAll(freshDb.words, [
          WordsCompanion.insert(
            arabic: 'ا',
            transliteration: 'w1',
            banglaMeaning: 'অর্থ১',
            englishMeaning: 'w1',
            wordType: 'বিশেষ্য',
            occurrenceCount: 10,
            dayNumber: 1,
            orderInDay: 1,
          ),
        ]);
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(freshDb)],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(S.startCta), findsOneWidget);
      expect(find.text(S.todayLessonDone), findsNothing);
    });
  });
}
