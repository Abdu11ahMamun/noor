import 'package:flutter/material.dart';

/// All text styles for the app. Never use inline TextStyle in widgets.
/// Usage: style: AppTextStyles.arabicHero
///
/// None of these styles carries a baked-in color (Sprint 7.4 — they used to
/// hardcode light-mode `AppColors` values, which rendered unchanged in dark
/// mode for any call site that didn't chain `.colored(...)` after them; see
/// docs/dark_mode_audit.md). Leaving `color` unset here means a bare
/// `Text(style: AppTextStyles.bnBody)` resolves its color from the nearest
/// `DefaultTextStyle`/`Theme`, which `AppTheme`'s `ColorScheme.onSurface`
/// already sets correctly per theme — so these styles are dark-mode-correct
/// by default, with `.colored(context.noor.X)` only needed for an
/// intentional accent, exactly as before.
class AppTextStyles {
  AppTextStyles._();

  // ─── Arabic (Amiri) ───────────────────────────────
  static const arabicHero = TextStyle(
    fontFamily: 'Amiri',
    fontSize: 44,
    fontWeight: FontWeight.w400,
    height: 1.9,
  );

  static const arabicLarge = TextStyle(
    fontFamily: 'Amiri',
    fontSize: 32,
    fontWeight: FontWeight.w400,
    height: 1.9,
  );

  static const arabicInline = TextStyle(
    fontFamily: 'Amiri',
    fontSize: 22,
    fontWeight: FontWeight.w400,
    height: 1.9,
  );

  // ─── Bengali heading (Noto Serif Bengali) ─────────
  static const bnHeading = TextStyle(
    fontFamily: 'NotoSerifBengali',
    fontSize: 22,
    fontWeight: FontWeight.w700,
  );

  static const bnSubheading = TextStyle(
    fontFamily: 'NotoSerifBengali',
    fontSize: 17,
    fontWeight: FontWeight.w600,
  );

  // ─── Bengali body (Noto Sans Bengali) ─────────────
  static const bnBody = TextStyle(
    fontFamily: 'NotoSansBengali',
    fontSize: 15,
    fontWeight: FontWeight.w400,
  );

  static const bnCaption = TextStyle(
    fontFamily: 'NotoSansBengali',
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
  );

  // ─── Numerals & UI (Inter fallback to system) ─────
  static const numeralDisplay = TextStyle(
    fontFamily: 'Inter',
    fontSize: 40,
    fontWeight: FontWeight.w700,
  );

  static const uiLabel = TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );

  // ─── Convenience modifiers ────────────────────────
  // Usage: AppTextStyles.bnHeading.colored(context.noor.accentTeal)
}

/// Extension for quick color/weight overrides without creating new consts.
extension TextStyleX on TextStyle {
  TextStyle colored(Color c) => copyWith(color: c);
  TextStyle sized(double s) => copyWith(fontSize: s);
  TextStyle weighted(FontWeight w) => copyWith(fontWeight: w);
}