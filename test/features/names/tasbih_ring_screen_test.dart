import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/database/app_database.dart';
import 'package:noor/core/database/database_provider.dart';
import 'package:noor/core/repositories/reviews_repository.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/features/names/tasbih_ring_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<List<int>> seedNames(int count) async {
    final ids = <int>[];
    for (var p = 1; p <= count; p++) {
      final id = await db.into(db.names99).insert(
            Names99Companion.insert(
              position: p,
              arabic: 'ا$p',
              transliteration: 't$p',
              bangla: 'বাংলা$p',
              english: 'english$p',
              occurrenceCount: const Value(null),
            ),
          );
      ids.add(id);
    }
    return ids;
  }

  // The currently-viewed bead pulses forever by design, so a bounded pump
  // is used instead of pumpAndSettle (same reasoning as Day Path).
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> pumpScreen(WidgetTester tester) async {
    // The ring + name card run taller than the default 800x600 test
    // viewport, which would push the prev/next buttons off-screen.
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const TasbihRingScreen(),
        ),
      ),
    );
    await settle(tester);
  }

  testWidgets('tapping a specific bead updates the displayed name card',
      (tester) async {
    await seedNames(99);
    await pumpScreen(tester);

    await tester.tap(find.byKey(const ValueKey('bead_42')));
    await settle(tester);

    expect(find.text('ا42'), findsOneWidget);
    expect(find.text('t42'), findsOneWidget);
    expect(find.text('বাংলা42'), findsOneWidget);
  });

  testWidgets('next button moves the viewed position forward and clamps '
      'at 99', (tester) async {
    await seedNames(99);
    await pumpScreen(tester);

    await tester.tap(find.byKey(const ValueKey('bead_97')));
    await settle(tester);
    expect(find.text('ا97'), findsOneWidget);

    await tester.tap(find.text('পরের বেড →'));
    await settle(tester);
    expect(find.text('ا98'), findsOneWidget);

    await tester.tap(find.text('পরের বেড →'));
    await settle(tester);
    expect(find.text('ا99'), findsOneWidget);

    final nextButton =
        tester.widget<TextButton>(find.widgetWithText(TextButton, 'পরের বেড →'));
    expect(nextButton.onPressed, isNull, reason: 'clamped at 99');
  });

  testWidgets('prev button moves the viewed position backward and clamps '
      'at 1', (tester) async {
    await seedNames(99);
    await pumpScreen(tester);

    // Starts at position 1 (fresh DB, nothing learned).
    expect(find.text('ا1'), findsOneWidget);

    final prevButton =
        tester.widget<TextButton>(find.widgetWithText(TextButton, '← আগের'));
    expect(prevButton.onPressed, isNull, reason: 'clamped at 1');

    await tester.tap(find.byKey(const ValueKey('bead_5')));
    await settle(tester);
    await tester.tap(find.text('← আগের'));
    await settle(tester);
    expect(find.text('ا4'), findsOneWidget);
  });

  testWidgets(
      'a counted bead and an uncounted bead render with a real visual '
      'difference (gold fill vs. no fill), not just "both render"',
      (tester) async {
    final ids = await seedNames(99);
    // Position 2 counted (bucket >= 2), position 3 deliberately left
    // uncounted. Neither is the initially-viewed bead (position 1), so
    // neither is wrapped in the pulsing ring — a clean decoration compare.
    await ReviewsRepository(db)
        .recordInitialLearning('n:${ids[1]}', InitialConfidence.okay);

    await pumpScreen(tester);

    final countedContainer = tester.widget<Container>(
      find.descendant(
        of: find.byKey(const ValueKey('bead_2')),
        matching: find.byType(Container),
      ),
    );
    final uncountedContainer = tester.widget<Container>(
      find.descendant(
        of: find.byKey(const ValueKey('bead_3')),
        matching: find.byType(Container),
      ),
    );

    final countedDecoration = countedContainer.decoration! as BoxDecoration;
    final uncountedDecoration =
        uncountedContainer.decoration! as BoxDecoration;

    expect(countedDecoration.color, isNotNull,
        reason: 'counted beads are gold-filled');
    expect(uncountedDecoration.color, isNull,
        reason: 'uncounted, non-divider beads have no fill');
    expect(countedDecoration.color, isNot(uncountedDecoration.color));
  });

  group('swipe navigation (additive — does not replace tap/prev/next)', () {
    testWidgets('swiping left moves to the next bead', (tester) async {
      await seedNames(99);
      await pumpScreen(tester);

      await tester.tap(find.byKey(const ValueKey('bead_5')));
      await settle(tester);
      expect(find.text('ا5'), findsOneWidget);

      // Negative dx = a leftward drag, i.e. a negative primaryVelocity —
      // the same "swipe left" this screen maps to "next".
      await tester.fling(
        find.byType(TasbihRingScreen),
        const Offset(-300, 0),
        800,
      );
      await settle(tester);

      expect(find.text('ا6'), findsOneWidget);
    });

    testWidgets('swiping right moves to the previous bead', (tester) async {
      await seedNames(99);
      await pumpScreen(tester);

      await tester.tap(find.byKey(const ValueKey('bead_5')));
      await settle(tester);
      expect(find.text('ا5'), findsOneWidget);

      await tester.fling(
        find.byType(TasbihRingScreen),
        const Offset(300, 0),
        800,
      );
      await settle(tester);

      expect(find.text('ا4'), findsOneWidget);
    });

    testWidgets(
        'swiping left past position 99 stays clamped at 99, no crash',
        (tester) async {
      await seedNames(99);
      await pumpScreen(tester);

      await tester.tap(find.byKey(const ValueKey('bead_99')));
      await settle(tester);
      expect(find.text('ا99'), findsOneWidget);

      await tester.fling(
        find.byType(TasbihRingScreen),
        const Offset(-300, 0),
        800,
      );
      await settle(tester);

      expect(find.text('ا99'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'swiping right below position 1 stays clamped at 1, no crash',
        (tester) async {
      await seedNames(99);
      await pumpScreen(tester);

      // Fresh DB starts at position 1 already.
      expect(find.text('ا1'), findsOneWidget);

      await tester.fling(
        find.byType(TasbihRingScreen),
        const Offset(300, 0),
        800,
      );
      await settle(tester);

      expect(find.text('ا1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tap-a-bead and prev/next buttons still work unchanged '
        'alongside swipe', (tester) async {
      await seedNames(99);
      await pumpScreen(tester);

      // Swipe once (left → next, position 1 → 2)...
      await tester.fling(
        find.byType(TasbihRingScreen),
        const Offset(-300, 0),
        800,
      );
      await settle(tester);
      expect(find.text('ا2'), findsOneWidget);

      // ...then the existing tap-a-bead path still works...
      await tester.tap(find.byKey(const ValueKey('bead_50')));
      await settle(tester);
      expect(find.text('ا50'), findsOneWidget);

      // ...and the existing prev button still works.
      await tester.tap(find.text('← আগের'));
      await settle(tester);
      expect(find.text('ا49'), findsOneWidget);
    });
  });

  group('ringRotationForPosition (TRACKER follow-up: "make it rotatable")',
      () {
    test('position 1 needs no rotation — it is already at the top',
        () {
      expect(ringRotationForPosition(1), 0);
    });

    test('position 50 rotates backward by its own natural angle offset',
        () {
      const expected = -(49 / 99) * 2 * pi;
      expect(ringRotationForPosition(50), closeTo(expected, 1e-9));
    });

    test('rotation grows more negative as position increases (no wrap, '
        'since positions are clamped 1..99, never cyclic)', () {
      final r1 = ringRotationForPosition(10);
      final r2 = ringRotationForPosition(90);
      expect(r2, lessThan(r1));
    });
  });

  group('bead ring rotates visually (additive to the swipe navigation '
      'above — every position change now animates the ring, not just '
      'swipe)', () {
    testWidgets(
        'a rotation wrapper exists around the beads and settles after a '
        'position change', (tester) async {
      await seedNames(99);
      await pumpScreen(tester);

      await tester.tap(find.byKey(const ValueKey('bead_42')));
      // Let the 350ms rotation animation fully settle.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byKey(const ValueKey('bead_ring_rotation')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('renders without error in dark theme', (tester) async {
    await seedNames(99);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          home: const TasbihRingScreen(),
        ),
      ),
    );
    await settle(tester);
    expect(tester.takeException(), isNull);
  });
}
