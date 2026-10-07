import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/theme/app_colors.dart';
import 'package:noor/core/theme/noor_colors.dart';

/// WCAG 2.x relative luminance + contrast ratio, written out here (no
/// dependency) so the thresholds below are checkable by reading this file.
double _channel(double c) =>
    c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4).toDouble();

double _luminance(Color c) =>
    0.2126 * _channel(c.r) + 0.7152 * _channel(c.g) + 0.0722 * _channel(c.b);

double contrastRatio(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final hi = max(la, lb);
  final lo = min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('contrastRatio matches known WCAG reference values', () {
    expect(contrastRatio(Colors.black, Colors.white), closeTo(21.0, 0.01));
    expect(contrastRatio(Colors.white, Colors.white), closeTo(1.0, 0.001));
  });

  final themes = {'light': NoorColors.light, 'dark': NoorColors.dark};

  for (final entry in themes.entries) {
    final name = entry.key;
    final noor = entry.value;

    group('$name theme', () {
      // Body-text pairs: full AA (4.5:1).
      final bodyPairs = <String, (Color, Color)>{
        'headingText on pageBg': (noor.headingText, noor.pageBg),
        'headingText on cardBg': (noor.headingText, noor.cardBg),
        'caption on pageBg': (noor.caption, noor.pageBg),
        'caption on cardBg': (noor.caption, noor.cardBg),
        // goldText is THE gold for text — full AA on both backgrounds.
        'goldText on pageBg': (noor.goldText, noor.pageBg),
        'goldText on cardBg': (noor.goldText, noor.cardBg),
      };
      bodyPairs.forEach((label, pair) {
        test('$label >= 4.5:1', () {
          final ratio = contrastRatio(pair.$1, pair.$2);
          expect(ratio, greaterThanOrEqualTo(4.5),
              reason: '$name: $label measured ${ratio.toStringAsFixed(2)}:1');
        });
      });

      // Accent pairs (buttons, icons, borders, fills, large/bold labels): 3:1.
      // `gold` is BRAND gold — non-text use only (fills, borders, icons,
      // progress fills, pill outlines). Light-mode brand gold is 2.80:1 on
      // the parchment PAGE background, so text — and anything else sitting
      // directly on pageBg that must be read — must use `goldText`, never
      // `gold`. It is therefore only asserted against cardBg (3.18:1, which
      // also clears the large-text bar for >= 28sp bold numerals there).
      final accentPairs = <String, Color>{
        'teal': noor.teal,
        'gold (non-text only)': noor.gold,
        'rubric': noor.rubric,
        'sage': noor.sage,
        'tealDeep': noor.tealDeep,
      };
      accentPairs.forEach((label, color) {
        final backgrounds = label.startsWith('gold')
            ? {'cardBg': noor.cardBg}
            : {'cardBg': noor.cardBg, 'pageBg': noor.pageBg};
        for (final bg in backgrounds.entries) {
          test('$label on ${bg.key} >= 3:1', () {
            final ratio = contrastRatio(color, bg.value);
            expect(ratio, greaterThanOrEqualTo(3.0),
                reason:
                    '$name: $label on ${bg.key} measured ${ratio.toStringAsFixed(2)}:1');
          });
        }
      });
    });
  }

  test('on-accent pairs used across screens stay legible', () {
    // Day Path: AppColors.ink icon on the gold / darkGold completed circle.
    expect(contrastRatio(AppColors.ink, AppColors.gold), greaterThanOrEqualTo(3));
    expect(contrastRatio(AppColors.ink, AppColors.darkGold),
        greaterThanOrEqualTo(3));
    // Day Path / buttons: near-white label on the teal / darkTeal fill.
    expect(contrastRatio(AppColors.parchmentBright, AppColors.teal),
        greaterThanOrEqualTo(3));
    expect(contrastRatio(AppColors.parchmentBright, AppColors.darkTeal),
        greaterThanOrEqualTo(3));
  });

  test('regression: the old unbranched tokens really were unreadable', () {
    // Documents WHY tealDeep needed a dark value — if someone "simplifies"
    // darkTealDeep back to tealDeep, the main tests above fail; this one
    // pins the measured failure so the reason survives.
    expect(contrastRatio(AppColors.tealDeep, AppColors.darkSurface),
        lessThan(1.5));
    expect(contrastRatio(AppColors.darkTealDeep, AppColors.darkSurface),
        greaterThanOrEqualTo(4.5));
  });
}
