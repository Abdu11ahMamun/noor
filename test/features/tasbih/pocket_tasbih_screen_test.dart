import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/l10n/strings_bn.dart';
import 'package:noor/core/repositories/tasbih_sessions_repository.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/core/utils/bn_digits.dart';
import 'package:noor/features/tasbih/pocket_tasbih_screen.dart';
import 'package:noor/shared/widgets/bead_ring.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  // The active bead's PulseRing (added alongside the BeadRing visual) is
  // an intentionally-forever repeating animation, so pumpAndSettle() would
  // never return once count > 0 — a bounded pump is used instead
  // throughout this file, same reasoning as tasbih_ring_screen_test.dart.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Pumps a base screen with a button that PUSHES PocketTasbihScreen via
  /// a real Navigator, and returns the [GlobalKey] so tests can drive a
  /// genuine pop — not just call the save method directly, since the
  /// whole point is proving the navigation-lifecycle hook actually fires.
  Future<GlobalKey<NavigatorState>> pumpAndOpen(WidgetTester tester) async {
    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          navigatorKey: navKey,
          home: const Scaffold(body: SizedBox.shrink()),
        ),
      ),
    );

    navKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const PocketTasbihScreen()),
    );
    await settle(tester);
    return navKey;
  }

  Future<void> tapCounter(WidgetTester tester, int times) async {
    for (var i = 0; i < times; i++) {
      await tester.tap(find.byKey(const ValueKey('tasbih_tap_area')));
      await tester.pump();
    }
    await settle(tester);
  }

  testWidgets('tapping increments the displayed count with correct '
      'Bengali digit formatting', (tester) async {
    await pumpAndOpen(tester);

    await tapCounter(tester, 7);

    expect(find.text(toBn(7)), findsOneWidget);
    expect(toBn(7), '৭'); // sanity check on the formatting itself
  });

  group('reset confirmation', () {
    testWidgets('shows a confirmation dialog, does not reset on dismissal',
        (tester) async {
      await pumpAndOpen(tester);
      await tapCounter(tester, 5);

      await tester.tap(find.byKey(const ValueKey('reset_button')));
      await settle(tester);

      expect(find.text(S.confirmAreYouSure), findsOneWidget);

      // Dismiss via Cancel — count must be untouched.
      await tester.tap(find.text(S.cancel));
      await settle(tester);

      expect(find.text(toBn(5)), findsOneWidget);
    });

    testWidgets('zeroes the count only after explicit confirmation',
        (tester) async {
      await pumpAndOpen(tester);
      await tapCounter(tester, 5);

      await tester.tap(find.byKey(const ValueKey('reset_button')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('confirm_reset')));
      await settle(tester);

      expect(find.text(toBn(0)), findsOneWidget);
      expect(find.text(toBn(5)), findsNothing);
    });
  });

  group('auto-save on navigating away', () {
    testWidgets(
        'navigating back with count > 0 persists a session — proven by '
        'actually driving a pop and reading the repository afterward, not '
        'by calling the save method directly', (tester) async {
      final navKey = await pumpAndOpen(tester);
      await tapCounter(tester, 12);

      // A real back-navigation, not a direct saveIfNeeded() call.
      navKey.currentState!.pop();
      await settle(tester);

      final repo = TasbihSessionsRepository(db);
      expect(await repo.getAllTimeTotalCount(), 12);
      final rows = await db.select(db.tasbihSessions).get();
      expect(rows, hasLength(1));
      expect(rows.single.count, 12);
      expect(rows.single.durationSeconds, greaterThanOrEqualTo(0));
    });

    testWidgets('navigating back with count == 0 saves nothing',
        (tester) async {
      final navKey = await pumpAndOpen(tester);
      // No taps at all.

      navKey.currentState!.pop();
      await settle(tester);

      expect(await db.select(db.tasbihSessions).get(), isEmpty);
    });

    testWidgets('resetting back to 0 before leaving saves nothing',
        (tester) async {
      final navKey = await pumpAndOpen(tester);
      await tapCounter(tester, 4);
      await tester.tap(find.byKey(const ValueKey('reset_button')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('confirm_reset')));
      await settle(tester);

      navKey.currentState!.pop();
      await settle(tester);

      expect(await db.select(db.tasbihSessions).get(), isEmpty);
    });
  });

  group('bead ring visual (TRACKER follow-up: "make the tasbih more '
      'visualistic")', () {
    testWidgets('renders a BeadRing showing the current lap progress',
        (tester) async {
      await pumpAndOpen(tester);
      await tapCounter(tester, 5);

      final ring = tester.widget<BeadRing>(find.byType(BeadRing));
      expect(ring.filledCount, 5);
      expect(ring.totalBeads, kTasbihLapSize);
    });

    testWidgets(
        'a full lap (33 taps) fills the whole ring and shows 1 completed '
        'cycle', (tester) async {
      await pumpAndOpen(tester);
      await tapCounter(tester, kTasbihLapSize);

      final ring = tester.widget<BeadRing>(find.byType(BeadRing));
      expect(ring.filledCount, kTasbihLapSize);
      expect(find.textContaining('১'), findsWidgets); // completed cycles: ১
    });

    testWidgets('the 34th tap wraps the ring back to 1 filled bead',
        (tester) async {
      await pumpAndOpen(tester);
      await tapCounter(tester, kTasbihLapSize + 1);

      final ring = tester.widget<BeadRing>(find.byType(BeadRing));
      expect(ring.filledCount, 1);
    });
  });

  testWidgets('renders without error in dark theme', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          home: const PocketTasbihScreen(),
        ),
      ),
    );
    await settle(tester);
    expect(tester.takeException(), isNull);
  });
}
