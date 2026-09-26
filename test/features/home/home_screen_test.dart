import 'package:drift/drift.dart' show Value;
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
import 'package:noor/features/settings/settings_screen.dart';
import 'package:noor/features/tasbih/pocket_tasbih_screen.dart';
import 'package:noor/core/utils/bn_digits.dart';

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

  testWidgets(
      'a dead-center tap on the settings gear pushes AppRoutes.settings '
      'specifically (TRACKER Sprint 7.2 — was previously a bare, unwired '
      'Icon)', (tester) async {
    final observer = _RouteCapture();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          onGenerateRoute: AppRouter.onGenerateRoute,
          navigatorObservers: [observer],
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(observer.pushedRouteNames, contains(AppRoutes.settings));
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets(
      'an off-center tap near (not exactly on) the gear icon still '
      'navigates — this is the real-device failure mode a dead-center '
      "tester.tap() can't catch (real fingers rarely land on an exact "
      '24×24 target)', (tester) async {
    final observer = _RouteCapture();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          onGenerateRoute: AppRouter.onGenerateRoute,
          navigatorObservers: [observer],
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 18px from the icon's own center: outside the RAW 24×24 icon glyph
    // (half-width 12) but inside the padded ~48×48 tap target (half-width
    // 24) the fix adds. Against the pre-fix code (bare Icon, no Padding,
    // no HitTestBehavior.opaque) this point hits nothing interactive at
    // all and the tap is silently swallowed — which is exactly the bug
    // the real-device report described. A plain tester.tap() (which taps
    // dead-center) would have passed against the old code too, which is
    // why the original Sprint 7.2 test never caught this.
    final iconCenter = tester.getCenter(find.byIcon(Icons.settings_outlined));
    await tester.tapAt(iconCenter + const Offset(18, 0));
    await tester.pumpAndSettle();

    expect(observer.pushedRouteNames, contains(AppRoutes.settings));
    expect(find.byType(SettingsScreen), findsOneWidget);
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

  group('H3: garden strip + daily spark', () {
    testWidgets(
        'garden strip: overdue review → wilting dot + needs-care text',
        (tester) async {
      // Shared `db`'s two reviews are both far in the future (healthy) —
      // add a third, overdue one to force the "needs care" branch.
      await ReviewsRepository(db).recordInitialLearning(
        'w:999',
        InitialConfidence.hard,
        now: now.subtract(const Duration(days: 1)),
      );

      await pumpHome(tester);
      await tester.pumpAndSettle();

      expect(find.text('১টি গাছের যত্ন প্রয়োজন →'), findsOneWidget);
      expect(find.text(S.gardenAllHealthy), findsNothing);
    });

    testWidgets('garden strip: nothing overdue → all-healthy text',
        (tester) async {
      // Shared `db`'s two reviews are both due days from now → healthy.
      await pumpHome(tester);
      await tester.pumpAndSettle();

      expect(find.text(S.gardenAllHealthy), findsOneWidget);
      expect(find.textContaining('যত্ন প্রয়োজন'), findsNothing);
    });

    testWidgets('ayah spark renders when a qualifying ayah exists',
        (tester) async {
      final freshDb = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(freshDb.close);

      final surahId = await freshDb.into(freshDb.surahs).insert(
            SurahsCompanion.insert(
              surahNo: 112,
              nameAr: 'الإخلاص',
              nameBn: 'আল-ইখলাস',
              nameMeaningBn: 'একনিষ্ঠতা',
              ayatCount: 4,
              revelation: 'মাক্কী',
              contextNoteBn: 'নোট',
            ),
          );
      final wordId = await freshDb.into(freshDb.words).insert(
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
          );
      await freshDb.into(freshDb.surahWords).insert(
            SurahWordsCompanion.insert(
              surahId: surahId,
              ayahNo: 1,
              wordPosition: 1,
              arabic: 'اللَّهُ',
              transliteration: 'Allahu',
              banglaGloss: 'আল্লাহ',
              linkedWordId: Value(wordId),
            ),
          );
      await freshDb.into(freshDb.ayahTranslations).insert(
            AyahTranslationsCompanion.insert(
              surahId: surahId,
              ayahNo: 1,
              banglaText: 'তিনিই আল্লাহ।',
            ),
          );
      await ReviewsRepository(freshDb)
          .recordInitialLearning('w:$wordId', InitialConfidence.okay, now: now);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(freshDb)],
          child: MaterialApp(theme: AppTheme.light(), home: const HomeScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(S.dailySpark), findsOneWidget);
      expect(find.text('তিনিই আল্লাহ।'), findsOneWidget);
      expect(find.textContaining('আল-ইখলাস'), findsOneWidget);
      expect(find.text(S.didYouKnow), findsNothing);
    });

    testWidgets(
        'falls back to the fact card when no ayah qualifies yet',
        (tester) async {
      final freshDb = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(freshDb.close);

      final wordId = await freshDb.into(freshDb.words).insert(
            WordsCompanion.insert(
              arabic: 'اللَّه',
              transliteration: 'Allah',
              banglaMeaning: 'আল্লাহ',
              englishMeaning: 'Allah',
              wordType: 'বিশেষ্য',
              occurrenceCount: 2550,
              dayNumber: 1,
              orderInDay: 1,
              hookFactBn: const Value('কুরআনের সবচেয়ে বেশিবার আসা নাম'),
            ),
          );
      await ReviewsRepository(freshDb)
          .recordInitialLearning('w:$wordId', InitialConfidence.okay, now: now);
      // No surah content seeded at all — ayah spark cannot qualify.

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(freshDb)],
          child: MaterialApp(theme: AppTheme.light(), home: const HomeScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(S.didYouKnow), findsOneWidget);
      expect(find.text('কুরআনের সবচেয়ে বেশিবার আসা নাম'), findsOneWidget);
      expect(find.text(S.dailySpark), findsNothing);
    });

    testWidgets(
        'omits the spark section entirely for a brand-new user (neither '
        'ayah nor fact-carrying word exists)', (tester) async {
      // Shared `db` has 2 learned words but NEITHER has a hookFactBn, and
      // no surah content is seeded — the true baseline for this suite.
      await pumpHome(tester);
      await tester.pumpAndSettle();

      expect(find.text(S.dailySpark), findsNothing);
      expect(find.text(S.didYouKnow), findsNothing);
    });
  });

  group('Home Pocket Tasbih card', () {
    testWidgets('renders with the label and starts at 0', (tester) async {
      await pumpHome(tester);
      await tester.pumpAndSettle();

      expect(find.text(S.pocketTasbih), findsOneWidget);
      expect(find.text(toBn(0)), findsOneWidget);
    });

    testWidgets('tapping the ring increments the displayed count',
        (tester) async {
      await pumpHome(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('home_tasbih_tap_area')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('home_tasbih_tap_area')));
      await tester.pump();

      expect(find.text(toBn(2)), findsOneWidget);
    });

    testWidgets(
        'tapping the open-full-screen affordance pushes PocketTasbihScreen '
        'without incrementing the count', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.light(),
            onGenerateRoute: AppRouter.onGenerateRoute,
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('home_tasbih_open_full')));
      await tester.pumpAndSettle();

      expect(find.byType(PocketTasbihScreen), findsOneWidget);
    });

    testWidgets(
        'the app backgrounding (paused lifecycle) persists accumulated '
        'taps — Home never disposes on its own, so this is the only save '
        'signal this card gets', (tester) async {
      await pumpHome(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('home_tasbih_tap_area')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('home_tasbih_tap_area')));
      await tester.pump();

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();

      final rows = await db.select(db.tasbihSessions).get();
      expect(rows, hasLength(1));
      expect(rows.single.count, 2);

      // The visible count resets to 0 after the save (matches
      // HomeTasbihNotifier's reset-after-save contract).
      expect(find.text(toBn(0)), findsOneWidget);
    });
  });
}

/// Records the `settings.name` of every route pushed through the
/// Navigator it's attached to — lets a test assert on the SPECIFIC route
/// pushed rather than just "some screen appeared," which is what the
/// task explicitly asked for when verifying the settings-gear fix.
class _RouteCapture extends NavigatorObserver {
  final List<String?> pushedRouteNames = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushedRouteNames.add(route.settings.name);
    super.didPush(route, previousRoute);
  }
}
