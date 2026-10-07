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
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/utils/bn_digits.dart';
import 'package:noor/features/journey/share_card_screen.dart';
import 'package:noor/features/session/session_complete_screen.dart';
import 'package:noor/shared/widgets/bottom_nav_shell.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  // The ember burst is a one-shot, FINITE AnimationController (unlike
  // Tasbih's forever-pulsing bead), so pumpAndSettle() terminates fine
  // here — no bounded-pump workaround needed.
  Future<void> pumpScreen(
    WidgetTester tester, {
    int newLearned = 1,
    int correctCount = 1,
    int totalQuestions = 1,
    double coverageBeforeSession = 0,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: SessionCompleteScreen(
            newLearned: newLearned,
            correctCount: correctCount,
            totalQuestions: totalQuestions,
            flashcardElapsedSeconds: 120,
            coverageBeforeSession: coverageBeforeSession,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<int> seedWord({
    required int day,
    required int occurrenceCount,
    bool reviewed = false,
  }) async {
    final id = await db.into(db.words).insert(
          WordsCompanion.insert(
            arabic: 'ا$day$occurrenceCount',
            transliteration: 't',
            banglaMeaning: 'অর্থ',
            englishMeaning: 'meaning',
            wordType: 'বিশেষ্য',
            occurrenceCount: occurrenceCount,
            dayNumber: day,
            orderInDay: 1,
          ),
        );
    if (reviewed) {
      await ReviewsRepository(db)
          .recordInitialLearning('w:$id', InitialConfidence.okay);
    }
    return id;
  }

  testWidgets('logs the session on entry, no button required', (tester) async {
    await seedWord(day: 1, occurrenceCount: 500, reviewed: true);
    await seedWord(day: 2, occurrenceCount: 800);

    await pumpScreen(tester, newLearned: 3, correctCount: 2, totalQuestions: 3);

    final rows = await db.select(db.sessions).get();
    expect(rows, hasLength(1));
    expect(rows.single.newLearned, 3);
    expect(rows.single.quizCorrect, 2);
    expect(rows.single.quizTotal, 3);
  });

  testWidgets('renders the heading and both stat lines keyed off newLearned',
      (tester) async {
    await seedWord(day: 1, occurrenceCount: 500, reviewed: true);
    await seedWord(day: 2, occurrenceCount: 800);

    await pumpScreen(tester, newLearned: 4);

    expect(find.text(S.todayAchievement), findsOneWidget);
    expect(find.text('${toBn(4)}${S.wordsStrengthened}'), findsOneWidget);
    expect(find.text('${toBn(4)}${S.newSprouts}'), findsOneWidget);
  });

  testWidgets(
      'coverage counter settles on the REAL freshly-queried "after" value',
      (tester) async {
    // Only this one word is ever learned — "after" must reflect exactly
    // its occurrence count, computed fresh, not the "before" value passed
    // in untouched.
    await seedWord(day: 1, occurrenceCount: 7743, reviewed: true);

    await pumpScreen(tester, coverageBeforeSession: 0);

    // 7743 / 77430 * 100 = 10%.
    expect(find.textContaining('১০%'), findsOneWidget);
  });

  group('tomorrow teaser', () {
    testWidgets(
        'shows only the occurrence count of the next unattempted day\'s '
        'first word — the word itself stays withheld', (tester) async {
      await seedWord(day: 1, occurrenceCount: 500, reviewed: true);
      await seedWord(day: 2, occurrenceCount: 1080);

      await pumpScreen(tester);

      expect(find.textContaining(toBnFormatted(1080)), findsOneWidget);
      expect(find.textContaining(S.tomorrowTeaser), findsOneWidget);
    });

    testWidgets(
        'EDGE CASE: the final seeded day is already complete → shows the '
        'curriculum-complete message instead of crashing or showing an '
        'empty teaser', (tester) async {
      // Only ONE day exists, and it's already fully attempted —
      // getCurrentDayNumber() clamps to this same day (its own documented
      // fallback), and isDayComplete() on it is true: no "tomorrow" left.
      await seedWord(day: 1, occurrenceCount: 500, reviewed: true);

      await pumpScreen(tester);

      expect(tester.takeException(), isNull);
      expect(find.text(S.allWordsLearnedTeaser), findsOneWidget);
    });
  });

  testWidgets('শেয়ার করি navigates to the real ShareCardScreen',
      (tester) async {
    // Pre-award so this test's own seeded word doesn't ALSO trip a fresh
    // first_sprout ceremony dialog that would block the share tap below
    // — that side effect is exercised deliberately in its own group.
    await BadgesRepository(db).awardBadge('first_sprout');
    await seedWord(day: 1, occurrenceCount: 500, reviewed: true);
    await pumpScreen(tester);

    await tester.tap(find.byKey(const ValueKey('share_button')));
    await tester.pumpAndSettle();

    expect(find.byType(ShareCardScreen), findsOneWidget);
  });

  testWidgets('হোমে ফিরি navigates to Home (BottomNavShell)', (tester) async {
    await BadgesRepository(db).awardBadge('first_sprout');
    await seedWord(day: 1, occurrenceCount: 500, reviewed: true);
    await pumpScreen(tester);

    await tester.tap(find.byKey(const ValueKey('go_home_button')));
    await tester.pumpAndSettle();

    expect(find.byType(BottomNavShell), findsOneWidget);
    expect(find.byType(SessionCompleteScreen), findsNothing);
  });

  testWidgets(
      'হোমে ফিরি tapped BEFORE the sequence settles still shows an '
      "earned badge's ceremony — never silently skipped", (tester) async {
    await seedWord(day: 1, occurrenceCount: 500, reviewed: true);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const SessionCompleteScreen(
            newLearned: 1,
            correctCount: 1,
            totalQuestions: 1,
            flashcardElapsedSeconds: 60,
            coverageBeforeSession: 0,
          ),
        ),
      ),
    );
    // Deliberately a SHORT bounded pump, not pumpAndSettle — genuinely
    // catches the screen well before its own ~2.9s auto-settle point,
    // proving the home tap's safety-net trigger (not the timer) is what
    // shows the ceremony here.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byKey(const ValueKey('go_home_button')));
    await tester.pumpAndSettle();

    expect(find.text('প্রথম চারা'), findsOneWidget);
    // Still sitting on the dialog — hasn't navigated home yet, since the
    // ceremony must be dismissed first.
    expect(find.byType(BottomNavShell), findsNothing);

    await tester.tap(find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text(S.alhamdulillah),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(BottomNavShell), findsOneWidget);
  });

  testWidgets('no newly-earned badge → home tap navigates straight through, '
      'no dialog', (tester) async {
    await BadgesRepository(db).awardBadge('first_sprout');
    await seedWord(day: 1, occurrenceCount: 500, reviewed: true);

    await pumpScreen(tester, newLearned: 1);
    await tester.tap(find.byKey(const ValueKey('go_home_button')));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(BottomNavShell), findsOneWidget);
  });

  testWidgets(
      'respects disableAnimations: settles instantly, no ember particles, '
      'final coverage value shown immediately', (tester) async {
    await seedWord(day: 1, occurrenceCount: 7743, reviewed: true);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.light(),
            onGenerateRoute: AppRouter.onGenerateRoute,
            home: const SessionCompleteScreen(
              newLearned: 1,
              correctCount: 1,
              totalQuestions: 1,
              flashcardElapsedSeconds: 60,
              coverageBeforeSession: 0,
            ),
          ),
        ),
      ),
    );
    // A single pump (not pumpAndSettle/a wait) — proves everything is
    // ALREADY in its final state on the very first frame, not merely
    // reachable eventually.
    await tester.pump();

    expect(find.text(S.todayAchievement), findsOneWidget);
    expect(find.textContaining('১০%'), findsOneWidget);
    expect(find.byKey(const ValueKey('ember_layer')), findsNothing);
  });
  testWidgets('renders without error in dark theme (mid-sequence and settled)',
      (tester) async {
    await BadgesRepository(db).awardBadge('first_sprout');
    await seedWord(day: 1, occurrenceCount: 500, reviewed: true);
    await seedWord(day: 2, occurrenceCount: 1080);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const SessionCompleteScreen(
            newLearned: 1,
            correctCount: 1,
            totalQuestions: 1,
            flashcardElapsedSeconds: 60,
            coverageBeforeSession: 0,
          ),
        ),
      ),
    );
    // Mid-sequence: embers painting + counter animating.
    await tester.pump(const Duration(milliseconds: 800));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
