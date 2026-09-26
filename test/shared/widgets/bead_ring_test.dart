import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/theme/app_theme.dart';
import 'package:noor/shared/widgets/bead_ring.dart';
import 'package:noor/shared/widgets/pulse_ring.dart';

void main() {
  Future<void> pump(WidgetTester tester, BeadRing ring) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light(), home: Scaffold(body: ring)),
    );
  }

  // PulseRing (wrapping the active bead) renders its OWN Container for the
  // pulsing halo, colored with an alpha-faded copy of its pulse color — it
  // would otherwise be miscounted as an extra filled bead. Bead dots are
  // the only Containers keyed 'bead_ring_dot_*', so filter on that.
  int filledDotCount(WidgetTester tester) {
    return tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(BeadRing),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Container &&
                  (w.key as ValueKey?)?.value
                          ?.toString()
                          .startsWith('bead_ring_dot_') ==
                      true,
            ),
          ),
        )
        .where((c) => (c.decoration as BoxDecoration?)?.color != null)
        .length;
  }

  testWidgets('renders totalBeads dots, filledCount of them gold-filled',
      (tester) async {
    await pump(
      tester,
      const BeadRing(totalBeads: 33, filledCount: 5, diameter: 140),
    );

    expect(filledDotCount(tester), 5);
  });

  testWidgets('filledCount 0 → no dot is filled, no pulse shown',
      (tester) async {
    await pump(
      tester,
      const BeadRing(totalBeads: 33, filledCount: 0, diameter: 140),
    );

    expect(filledDotCount(tester), 0);
    expect(find.byType(PulseRing), findsNothing);
  });

  testWidgets(
      'the most recently filled bead (index filledCount - 1) pulses',
      (tester) async {
    await pump(
      tester,
      const BeadRing(totalBeads: 33, filledCount: 5, diameter: 140),
    );

    expect(find.byType(PulseRing), findsOneWidget);
    // The pulsing bead must itself be one of the filled ones — index 4
    // (filledCount - 1), found by its key, not by type (PulseRing wraps
    // the dot alongside its OWN halo Container, so a bare
    // find.byType(Container) under it would match two widgets).
    final pulsedDot = tester.widget<Container>(
      find.descendant(
        of: find.byType(PulseRing),
        matching: find.byKey(const ValueKey('bead_ring_dot_4')),
      ),
    );
    expect((pulsedDot.decoration as BoxDecoration).color, isNotNull);
  });

  testWidgets('centerChild renders inside the ring', (tester) async {
    await pump(
      tester,
      const BeadRing(
        totalBeads: 33,
        filledCount: 12,
        diameter: 140,
        centerChild: Text('১২'),
      ),
    );

    expect(find.text('১২'), findsOneWidget);
  });

  testWidgets('a full lap (filledCount == totalBeads) fills every bead',
      (tester) async {
    await pump(
      tester,
      const BeadRing(totalBeads: 33, filledCount: 33, diameter: 140),
    );

    expect(filledDotCount(tester), 33);
  });
}
