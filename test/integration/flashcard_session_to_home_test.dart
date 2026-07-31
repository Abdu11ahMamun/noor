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

/// Acceptance gate for the H1+H2 Home work: proves the full chain — finish
/// a flashcard session → a `sessions` row is actually written →
/// `hasLoggedSessionToday()` → `todayLessonProvider.isComplete` → Home
/// renders the done state — works end to end, not just in isolated
/// provider/widget tests.
void main() {
  testWidgets(
      'completing day 1\'s flashcard session logs a session for today and '
      'Home shows the done state, not the শুরু করি button', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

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

    // A plain `home:`/`initialRoute:` for a deep path like '/flashcard'
    // makes MaterialApp synthesize an ancestor route for '/' too (the
    // real splash screen, with its own 1800ms navigation timer) — so a
    // navigatorKey + explicit push is used instead, same fix as the
    // router tests use.
    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          navigatorKey: navKey,
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const SizedBox.shrink(),
        ),
      ),
    );
    navKey.currentState!.pushReplacementNamed(AppRoutes.flashcard);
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

    // Word 1 of 2 — not the last, so no session should be logged yet.
    await completeOneWord(S.easy);
    expect(await SessionsRepository(db).hasLoggedSessionToday(), isFalse,
        reason: 'session must not be logged until the LAST word completes');

    // Word 2 of 2 — the last one, this is where logSession() fires.
    await completeOneWord(S.okay);

    // ── Flashcard completion screen ─────────────────────────────────
    expect(find.text('আজকের ৫টি শব্দ শেষ! ✦'), findsOneWidget);

    // A sessions row now exists for today.
    final sessions = await db.select(db.sessions).get();
    expect(sessions, hasLength(1));
    expect(sessions.single.newLearned, 2, reason: 'wordCount for day 1');
    expect(sessions.single.reviewsDone, 0);
    expect(sessions.single.quizCorrect, 0);
    expect(sessions.single.quizTotal, 0);
    expect(sessions.single.secondsSpent, greaterThanOrEqualTo(0));

    final sessionsRepo = SessionsRepository(db);
    expect(await sessionsRepo.hasLoggedSessionToday(), isTrue);

    // todayLessonProvider resolves isComplete=true from that same row.
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    final lesson = await container.read(todayLessonProvider.future);
    expect(lesson.isComplete, isTrue);

    // ── Tap "হোমে ফিরি" → Home renders the done state, not the button ──
    await tester.tap(find.text(S.goHome));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text(S.todayLessonDone), findsOneWidget);
    expect(find.text(S.startCta), findsNothing);
  });
}
