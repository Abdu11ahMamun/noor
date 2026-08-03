import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/l10n/strings_bn.dart';
import 'package:noor/core/router/app_router.dart';
import 'package:noor/features/day_path/day_path_screen.dart';
import 'package:noor/features/flashcard/flashcard_screen.dart';
import 'package:noor/features/games/scramble_screen.dart';
import 'package:noor/features/journey/badges_screen.dart';
import 'package:noor/features/journey/garden_screen.dart';
import 'package:noor/features/journey/share_card_screen.dart';
import 'package:noor/features/names/tasbih_ring_screen.dart';
import 'package:noor/features/refrains/refrain_detail_screen.dart';
import 'package:noor/features/refrains/refrains_hub_screen.dart';
import 'package:noor/features/surahs/surah_list_screen.dart';
import 'package:noor/features/surahs/surah_reader_screen.dart';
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
      // AppRoutes.surahs / AppRoutes.surahReader are the same story as
      // refrains/refrainDetail, now with the real screens (Sprint 4.3).
      // AppRoutes.names is NOT here either — it now resolves to the real
      // TasbihRingScreen (Sprint 4.4), see the dedicated test below (its
      // pulsing current-bead ring means pumpAndSettle can't be used).
      // AppRoutes.journey / AppRoutes.garden are also NOT here — journey
      // now resolves to the real BottomNavShell(initialIndex: 3) and
      // garden to the real GardenScreen (Sprint 5.1), see the dedicated
      // tests below. AppRoutes.badges / AppRoutes.shareCard are NOT here
      // either — both now resolve to the real BadgesScreen/ShareCardScreen
      // (Sprint 5.2/5.3b). AppRoutes.scramble is NOT here either — it now
      // resolves to the real ScrambleScreen (Sprint 6.1), see the
      // dedicated tests below. AppRoutes.games itself stays a placeholder
      // — খেলা tab's own body is the real GamesHubScreen inside
      // BottomNavShell (see bottom_nav_shell_test.dart), so this named
      // route is unreachable in normal navigation, same as
      // AppRoutes.learn/journey.
      AppRoutes.learn,
      AppRoutes.nameDetail,
      AppRoutes.games,
      AppRoutes.memoryMatch,
      AppRoutes.dailyChallenge,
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

  testWidgets('surahs route renders the real SurahListScreen', (tester) async {
    final navigator = await pumpApp(tester);
    navigator.pushReplacementNamed(AppRoutes.surahs);
    await tester.pumpAndSettle();
    expect(find.byType(SurahListScreen), findsOneWidget);
  });

  testWidgets(
      'surahReader route threads an int id argument through to '
      'SurahReaderScreen, falls back to a placeholder without one',
      (tester) async {
    final navigator = await pumpApp(tester);

    navigator.pushReplacementNamed(AppRoutes.surahReader, arguments: 3);
    await tester.pumpAndSettle();
    expect(
      tester.widget<SurahReaderScreen>(find.byType(SurahReaderScreen)).surahId,
      3,
    );

    navigator.pushReplacementNamed(AppRoutes.surahReader);
    await tester.pumpAndSettle();
    expect(find.textContaining('শীঘ্রই আসছে'), findsOneWidget);
  });

  testWidgets('names route renders the real TasbihRingScreen', (tester) async {
    final navigator = await pumpApp(tester);
    navigator.pushReplacementNamed(AppRoutes.names);
    // TasbihRingScreen's current-bead ring pulses forever, so a bounded
    // pump is used instead of pumpAndSettle (same reasoning as Day Path).
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(TasbihRingScreen), findsOneWidget);
  });

  testWidgets(
      'journey route renders BottomNavShell on the আমার যাত্রা tab (index 3)',
      (tester) async {
    final navigator = await pumpApp(tester);
    navigator.pushReplacementNamed(AppRoutes.journey);
    // BottomNavShell's আমার যাত্রা tab embeds JourneyScreen, whose garden
    // strip pulses no animation itself but the shell keeps every tab
    // alive in an IndexedStack — a bounded pump is used defensively,
    // matching the pattern for every other screen with any provider
    // that resolves asynchronously.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(BottomNavShell), findsOneWidget);
    expect(find.text(S.badges), findsOneWidget);
  });

  testWidgets('garden route renders the real GardenScreen', (tester) async {
    final navigator = await pumpApp(tester);
    navigator.pushReplacementNamed(AppRoutes.garden);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(GardenScreen), findsOneWidget);
  });

  testWidgets('badges route renders the real BadgesScreen', (tester) async {
    final navigator = await pumpApp(tester);
    navigator.pushReplacementNamed(AppRoutes.badges);
    await tester.pumpAndSettle();
    expect(find.byType(BadgesScreen), findsOneWidget);
  });

  testWidgets('shareCard route renders the real ShareCardScreen',
      (tester) async {
    final navigator = await pumpApp(tester);
    navigator.pushReplacementNamed(AppRoutes.shareCard);
    await tester.pumpAndSettle();
    expect(find.byType(ShareCardScreen), findsOneWidget);
  });

  testWidgets('scramble route renders the real ScrambleScreen',
      (tester) async {
    final navigator = await pumpApp(tester);
    navigator.pushReplacementNamed(AppRoutes.scramble);
    await tester.pumpAndSettle();
    expect(find.byType(ScrambleScreen), findsOneWidget);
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
