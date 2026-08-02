import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/router/app_router.dart';
import 'package:noor/features/day_path/day_path_screen.dart';
import 'package:noor/features/flashcard/flashcard_screen.dart';
import 'package:noor/features/refrains/refrain_detail_screen.dart';
import 'package:noor/features/refrains/refrains_hub_screen.dart';
import 'package:noor/shared/widgets/bottom_nav_shell.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  // NOTE: initialRoute is deliberately avoided for deep paths — Flutter
  // synthesizes every ancestor route ('/', '/games', '/games/scramble'),
  // which would boot the real splash screen and its navigation timer.
  Future<NavigatorState> pumpApp(WidgetTester tester) async {
    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          navigatorKey: navKey,
          home: const SizedBox.shrink(),
          onGenerateRoute: AppRouter.onGenerateRoute,
        ),
      ),
    );
    return navKey.currentState!;
  }

  testWidgets('every unbuilt route resolves to a placeholder, never crashes',
      (tester) async {
    const placeholderRoutes = [
      AppRoutes.sessionComplete,
      // AppRoutes.home / AppRoutes.shell are NOT here — both now resolve
      // to the real BottomNavShell (TRACKER Sprint 2.1), see the
      // dedicated test below. AppRoutes.dayPath is also NOT here — it now
      // resolves to the real DayPathScreen (TRACKER Sprint 3.4).
      // AppRoutes.refrains is NOT here either — it now resolves to the
      // real RefrainsHubScreen (TRACKER Sprint 4.2); AppRoutes.refrainDetail
      // is also built now but still shows a placeholder with no arguments,
      // see the dedicated tests below (same pattern as AppRoutes.quiz).
      AppRoutes.learn,
      AppRoutes.surahs,
      AppRoutes.surahReader,
      AppRoutes.names,
      AppRoutes.nameDetail,
      AppRoutes.games,
      AppRoutes.scramble,
      AppRoutes.memoryMatch,
      AppRoutes.dailyChallenge,
      AppRoutes.journey,
      AppRoutes.garden,
      AppRoutes.badges,
      AppRoutes.shareCard,
      AppRoutes.tasbih,
      AppRoutes.settings,
      AppRoutes.about,
      AppRoutes.wordDetail,
    ];
    final navigator = await pumpApp(tester);
    for (final route in placeholderRoutes) {
      navigator.pushReplacementNamed(route);
      await tester.pumpAndSettle();
      expect(find.textContaining('শীঘ্রই আসছে'), findsOneWidget,
          reason: '$route should show the coming-soon placeholder');
    }
  });

  testWidgets('unknown route falls back to a placeholder', (tester) async {
    final navigator = await pumpApp(tester);
    navigator.pushNamed('/does-not-exist');
    await tester.pumpAndSettle();
    expect(find.textContaining('শীঘ্রই আসছে'), findsOneWidget);
  });

  testWidgets('quiz route without arguments shows placeholder, not a crash',
      (tester) async {
    final navigator = await pumpApp(tester);
    navigator.pushNamed(AppRoutes.quiz);
    await tester.pumpAndSettle();
    expect(find.textContaining('শীঘ্রই আসছে'), findsOneWidget);
  });

  testWidgets('home and shell routes both render the real BottomNavShell',
      (tester) async {
    final navigator = await pumpApp(tester);

    navigator.pushReplacementNamed(AppRoutes.home);
    await tester.pumpAndSettle();
    expect(find.byType(BottomNavShell), findsOneWidget);

    navigator.pushReplacementNamed(AppRoutes.shell);
    await tester.pumpAndSettle();
    expect(find.byType(BottomNavShell), findsOneWidget);
  });

  testWidgets('dayPath route renders the real DayPathScreen', (tester) async {
    final navigator = await pumpApp(tester);
    navigator.pushReplacementNamed(AppRoutes.dayPath);
    await tester.pumpAndSettle();
    expect(find.byType(DayPathScreen), findsOneWidget);
  });

  testWidgets(
      'flashcard route threads an int day argument through to '
      'FlashcardScreen, defaults to 1 without one', (tester) async {
    final navigator = await pumpApp(tester);

    navigator.pushReplacementNamed(AppRoutes.flashcard, arguments: 5);
    await tester.pumpAndSettle();
    expect(
      tester.widget<FlashcardScreen>(find.byType(FlashcardScreen)).day,
      5,
    );

    navigator.pushReplacementNamed(AppRoutes.flashcard);
    await tester.pumpAndSettle();
    expect(
      tester.widget<FlashcardScreen>(find.byType(FlashcardScreen)).day,
      1,
    );
  });

  testWidgets('refrains route renders the real RefrainsHubScreen',
      (tester) async {
    final navigator = await pumpApp(tester);
    navigator.pushReplacementNamed(AppRoutes.refrains);
    await tester.pumpAndSettle();
    expect(find.byType(RefrainsHubScreen), findsOneWidget);
  });

  testWidgets(
      'refrainDetail route threads an int id argument through to '
      'RefrainDetailScreen, falls back to a placeholder without one',
      (tester) async {
    final navigator = await pumpApp(tester);

    navigator.pushReplacementNamed(AppRoutes.refrainDetail, arguments: 7);
    await tester.pumpAndSettle();
    expect(
      tester.widget<RefrainDetailScreen>(find.byType(RefrainDetailScreen))
          .refrainId,
      7,
    );

    navigator.pushReplacementNamed(AppRoutes.refrainDetail);
    await tester.pumpAndSettle();
    expect(find.textContaining('শীঘ্রই আসছে'), findsOneWidget);
  });

  testWidgets('splash route renders the real splash screen', (tester) async {
    // '/' is a single segment, so initialRoute is safe here — and with a
    // `home:` set, pushNamed('/') would resolve to home instead of the
    // router, so initialRoute is also the only way to exercise it.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(onGenerateRoute: AppRouter.onGenerateRoute),
      ),
    );
    expect(find.text('নূর'), findsOneWidget);
    // Let the splash timer finish so no pending timers leak from the test.
    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pumpAndSettle();
  });
}
