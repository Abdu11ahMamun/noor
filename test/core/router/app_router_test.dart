import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/router/app_router.dart';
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
      // dedicated test below.
      AppRoutes.learn,
      AppRoutes.dayPath,
      AppRoutes.refrains,
      AppRoutes.refrainDetail,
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
