import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/l10n/strings_bn.dart';
import 'package:noor/core/repositories/sessions_repository.dart';
import 'package:noor/core/router/app_router.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/home/home_provider.dart';
import 'package:noor/features/home/home_screen.dart';

const _allahBangla = 'আল্লাহ';
const _allahArabic = 'اللَّه';
const _rabbBangla = 'প্রতিপালক';
const _rabbArabic = 'رَبّ';

/// Acceptance gate for Sprint 1.3: proves the full chain — flashcard (all
/// words) → quiz (all questions) → a `sessions` row with REAL numbers is
/// written → `hasLoggedSessionToday()` → `todayLessonProvider.isComplete`
/// → Home renders the done state — works end to end, not just in isolated
/// provider/widget tests.
void main() {
  late AppDatabase db;
  late GlobalKey<NavigatorState> navKey;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.batch((b) {
      b.insertAll(db.words, [
        WordsCompanion.insert(
          arabic: _allahArabic,
          transliteration: 'Allah',
          banglaMeaning: _allahBangla,
          englishMeaning: 'Allah',
          wordType: 'বিশেষ্য',
          occurrenceCount: 2550,
          dayNumber: 1,
          orderInDay: 1,
        ),
        WordsCompanion.insert(
          arabic: _rabbArabic,
          transliteration: 'Rabb',
          banglaMeaning: _rabbBangla,
          englishMeaning: 'Lord',
          wordType: 'বিশেষ্য',
          occurrenceCount: 971,
          dayNumber: 1,
          orderInDay: 2,
        ),
      ]);
    });
  });

  tearDown(() => db.close());

  /// Pumps the app and drives it from a fresh flashcard screen through
  /// both day-1 words to the quiz screen, mirroring the real Home→
  /// Flashcard navigation shape: Home's "শুরু করি" button does a PUSH
  /// (`pushNamed`), not a replace, so a placeholder "Home" stand-in is
  /// pushed-under here too — this matters for the back-navigation check
  /// below, which needs something real beneath Quiz on the stack.
  Future<void> driveFlashcardToQuiz(WidgetTester tester) async {
    navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          navigatorKey: navKey,
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const SizedBox.shrink(), // stand-in for Home
        ),
      ),
    );
    // A real push, matching Home's actual pushNamed(AppRoutes.flashcard).
    navKey.currentState!.pushNamed(AppRoutes.flashcard);
    await tester.pumpAndSettle();

    Future<void> completeOneWord(String confidenceLabel) async {
      await tester.tap(find.text(S.seeWord));
      await tester.pumpAndSettle();
      await tester.tap(find.text(S.seeInAyah));
      await tester.pumpAndSettle();
      await tester.tap(find.text(S.sayInOwnWords));
      await tester.pump();
      // The self-explain stage's CTA only enables 3s after arriving.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      await tester.tap(find.text(S.understood));
      await tester.pumpAndSettle();
      await tester.tap(find.text(confidenceLabel));
      await tester.pumpAndSettle();
    }

    await completeOneWord(S.easy); // word 1 of 2 (Allah)
    await completeOneWord(S.okay); // word 2 of 2 (Rabb) — triggers completion

    expect(find.text('আজকের ৫টি শব্দ শেষ! ✦'), findsOneWidget);
    expect(find.text(S.continueToQuiz), findsOneWidget);

    await tester.tap(find.text(S.continueToQuiz));
    await tester.pumpAndSettle();
  }

  /// Answers the current on-screen question by tapping the option whose
  /// text matches [optionText] — deterministic regardless of the
  /// provider's internal option-shuffling, since it targets the actual
  /// rendered label rather than position or id.
  Future<void> answerQuestion(
    WidgetTester tester, {
    required bool confident,
    required String optionText,
  }) async {
    await tester.tap(
      find.byKey(ValueKey(confident ? 'confidence_yes' : 'confidence_no')),
    );
    await tester.pump();
    await tester.tap(find.text(optionText));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('next')));
    await tester.pumpAndSettle();
  }

  testWidgets(
      'flashcard (2 words) → quiz (1 correct, 1 wrong) → session logged '
      'with real numbers → Home shows the done state', (tester) async {
    await driveFlashcardToQuiz(tester);

    // Quiz question order matches getWordsForDay's orderInDay: Allah
    // (index 0, even → meaningRecognition) then Rabb (index 1, odd →
    // wordRecognition) — see quiz_provider.dart's _init.
    // Q1: Arabic 'اللَّه' shown → pick its Bengali meaning. Answer RIGHT.
    await answerQuestion(tester, confident: true, optionText: _allahBangla);
    // Q2: Bengali 'প্রতিপালক' shown → pick the Arabic word. Answer WRONG
    // on purpose (tap Allah's Arabic, the distractor, not Rabb's). This
    // is the LAST question — answerQuestion's own "next" tap fires the
    // finished-state transition, which navigates straight to Session
    // Complete (no separate "tap to finish" screen exists anymore); that
    // screen's initState immediately calls logSession — its own trailing
    // pumpAndSettle() below already waits out the full reveal sequence.
    await answerQuestion(tester, confident: true, optionText: _allahArabic);

    // ── Landed on Session Complete, session already logged ───────────
    expect(find.text(S.todayAchievement), findsOneWidget);

    // Learning 2 brand-new words crosses the "first_sprout" badge
    // threshold (TRACKER Sprint 5.2) — the ceremony fires automatically
    // once the reveal sequence settles, so dismiss it here like a real
    // user would before continuing home.
    if (find.byType(AlertDialog).evaluate().isNotEmpty) {
      expect(find.text('প্রথম চারা'), findsOneWidget);
      // Session Complete's own gratitude line reuses the same
      // S.alhamdulillah string in its static copy (unrelated to the
      // dialog), so the dismiss button must be found scoped to the
      // dialog specifically, not by text alone.
      await tester.tap(find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(S.alhamdulillah),
      ));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byKey(const ValueKey('go_home_button')));
    await tester.pumpAndSettle();

    // ── A sessions row now exists with REAL, non-zero numbers ────────
    final sessions = await db.select(db.sessions).get();
    expect(sessions, hasLength(1));
    expect(sessions.single.newLearned, 2, reason: 'flashcard word count');
    expect(sessions.single.reviewsDone, 2, reason: '2 quiz questions answered');
    expect(sessions.single.quizCorrect, 1, reason: '1 of 2 answered right');
    expect(sessions.single.quizTotal, 2);
    expect(sessions.single.secondsSpent, greaterThanOrEqualTo(0));

    final sessionsRepo = SessionsRepository(db);
    expect(await sessionsRepo.hasLoggedSessionToday(), isTrue);

    // ── Landed on Home, done state, not the button ────────────────────
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text(S.todayLessonDone), findsOneWidget);
    expect(find.text(S.startCta), findsNothing);

    // todayLessonProvider resolves isComplete=true from that same row.
    // Read via the ALREADY-mounted widget tree's own container (not a
    // fresh standalone one) — a separate ProviderContainer's autoDispose
    // scheduling uses a Timer that flutter_test's testWidgets pending-
    // timer check doesn't reliably flush, even after container.dispose().
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    );
    final lesson = await container.read(todayLessonProvider.future);
    expect(lesson.isComplete, isTrue);
  });

  testWidgets(
      'GAP: backing out of quiz before finishing leaves no session logged '
      '(quiz is poppable back to Home mid-question)', (tester) async {
    await driveFlashcardToQuiz(tester);

    // Still on question 1, unanswered. Quiz sits on top of the pushed
    // Home stand-in, so it IS poppable — nothing currently prevents this.
    final quizContext = tester.element(find.byType(Scaffold).first);
    expect(Navigator.canPop(quizContext), isTrue,
        reason: 'documents that backing out of an unfinished quiz is '
            'currently possible — see TRACKER Sprint 1.3 note');

    // System back (Android back button / iOS swipe) — the quiz no longer has
    // an AppBar, so `tester.pageBack()`'s AppBar back-button lookup does not
    // apply; the pop itself is exactly what this test is about.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // Back on the Home stand-in, quiz abandoned mid-question.
    expect(find.byType(HomeScreen), findsNothing); // it's the SizedBox stand-in
    expect(await db.select(db.sessions).get(), isEmpty,
        reason: 'no session should exist for an abandoned quiz — and none '
            'does, but this is incidental (nothing logs until the finish '
            'button), not a deliberate guard against this path');
  });
}
