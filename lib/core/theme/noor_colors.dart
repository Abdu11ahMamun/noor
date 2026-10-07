import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The ONE theme-aware color mapping for the whole app (Sprint 7.4). Before
/// this, 22 screens each hand-wrote their own private `_Palette(isDark)`
/// class with the same getters — 22 copies of the same light/dark mapping,
/// plus several call sites that skipped the mapping entirely and reached
/// for a light-only `AppColors` token directly (see
/// docs/dark_mode_audit.md). `NoorColors` replaces all of that: register
/// [light]/[dark] on [ThemeData.extensions], then read it anywhere via
/// `context.noor`.
///
/// Field names deliberately match what every one of those 22 private
/// `_Palette` classes already called them (`pageBg`, `cardBg`,
/// `cardBorder`, `headingText`, `caption`, `teal`, `gold`, `rubric`,
/// `sage`, `tealDeep`) rather than inventing a parallel vocabulary — this
/// is the LEAST invasive version of the preferred mechanism: every screen's
/// own `palette.pageBg`-style call sites keep working completely
/// unchanged, only the `_Palette` class itself (and its
/// `Theme.of(context).brightness == Brightness.dark` construction line)
/// gets deleted in favor of `final palette = context.noor;`.
@immutable
class NoorColors extends ThemeExtension<NoorColors> {
  const NoorColors({
    required this.pageBg,
    required this.cardBg,
    required this.cardBorder,
    required this.headingText,
    required this.caption,
    required this.teal,
    required this.gold,
    required this.goldText,
    required this.rubric,
    required this.sage,
    required this.tealDeep,
  });

  /// Scaffold-level page background.
  final Color pageBg;

  /// Card/sheet fill — `parchmentBright` / `darkSurface`.
  final Color cardBg;

  /// Card borders, dividers, progress-track background (every screen's old
  /// `_Palette` used the same value for both roles already).
  final Color cardBorder;

  /// Primary (heading/body) text.
  final Color headingText;

  /// Secondary (caption) text.
  final Color caption;

  final Color teal;
  /// Brand gold — for FILLS, borders, icons, progress-bar fills and pill
  /// outlines only. Never for text: 2.80:1 on [pageBg], 3.18:1 on [cardBg]
  /// in light mode.
  final Color gold;

  /// Gold for TEXT — 4.63:1 on [pageBg], 5.26:1 on [cardBg] (light); in dark
  /// mode it is the same value as [gold] (#D9AE5C, 7.5:1+). The one allowed
  /// exception is a large display numeral (>= 28sp bold) on [cardBg], where
  /// brand gold's 3.18:1 clears the 3:1 large-text bar.
  final Color goldText;
  final Color rubric;

  /// No dark-specific value — measured 4.28:1 on `darkSurface` / 4.88:1 on
  /// `darkBg`, already clears the accent-contrast floor as-is (see
  /// docs/dark_mode_audit.md Q3/Q4) — reusing it unchanged is a deliberate
  /// decision, not an oversight.
  final Color sage;

  /// `AppColors.tealDeep`'s dark counterpart — see that constant's own doc
  /// comment for the chosen hex and measured contrast.
  final Color tealDeep;

  static const light = NoorColors(
    pageBg: AppColors.parchment,
    cardBg: AppColors.parchmentBright,
    cardBorder: AppColors.parchmentDeep,
    headingText: AppColors.ink,
    caption: AppColors.inkSoft,
    teal: AppColors.teal,
    gold: AppColors.gold,
    goldText: AppColors.goldText,
    rubric: AppColors.rubric,
    sage: AppColors.sage,
    tealDeep: AppColors.tealDeep,
  );

  static const dark = NoorColors(
    pageBg: AppColors.darkBg,
    cardBg: AppColors.darkSurface,
    cardBorder: AppColors.darkElevated,
    headingText: AppColors.darkTextPri,
    caption: AppColors.darkTextSec,
    teal: AppColors.darkTeal,
    gold: AppColors.darkGold,
    goldText: AppColors.darkGold,
    rubric: AppColors.darkRubric,
    sage: AppColors.sage,
    tealDeep: AppColors.darkTealDeep,
  );

  @override
  NoorColors copyWith({
    Color? pageBg,
    Color? cardBg,
    Color? cardBorder,
    Color? headingText,
    Color? caption,
    Color? teal,
    Color? gold,
    Color? goldText,
    Color? rubric,
    Color? sage,
    Color? tealDeep,
  }) {
    return NoorColors(
      pageBg: pageBg ?? this.pageBg,
      cardBg: cardBg ?? this.cardBg,
      cardBorder: cardBorder ?? this.cardBorder,
      headingText: headingText ?? this.headingText,
      caption: caption ?? this.caption,
      teal: teal ?? this.teal,
      gold: gold ?? this.gold,
      goldText: goldText ?? this.goldText,
      rubric: rubric ?? this.rubric,
      sage: sage ?? this.sage,
      tealDeep: tealDeep ?? this.tealDeep,
    );
  }

  @override
  NoorColors lerp(ThemeExtension<NoorColors>? other, double t) {
    if (other is! NoorColors) return this;
    return NoorColors(
      pageBg: Color.lerp(pageBg, other.pageBg, t)!,
      cardBg: Color.lerp(cardBg, other.cardBg, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      headingText: Color.lerp(headingText, other.headingText, t)!,
      caption: Color.lerp(caption, other.caption, t)!,
      teal: Color.lerp(teal, other.teal, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldText: Color.lerp(goldText, other.goldText, t)!,
      rubric: Color.lerp(rubric, other.rubric, t)!,
      sage: Color.lerp(sage, other.sage, t)!,
      tealDeep: Color.lerp(tealDeep, other.tealDeep, t)!,
    );
  }
}

/// `context.noor` — the one way the rest of the app reads theme-aware
/// color. Falls back to [NoorColors.light] only if the extension somehow
/// isn't registered (it always is via [AppTheme]) rather than throwing, so
/// a test that builds a bare [MaterialApp] without going through [AppTheme]
/// still renders instead of crashing.
extension NoorColorsX on BuildContext {
  NoorColors get noor =>
      Theme.of(this).extension<NoorColors>() ?? NoorColors.light;
}
