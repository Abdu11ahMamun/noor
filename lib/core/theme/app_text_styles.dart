import 'package:flutter/material.dart';
import 'app_colors.dart';

/// All text styles for the app. Never use inline TextStyle in widgets.
/// Usage: style: AppTextStyles.arabicHero
class AppTextStyles {
  AppTextStyles._();

  // ─── Arabic (Amiri) ───────────────────────────────
  static const arabicHero = TextStyle(
    fontFamily: 'Amiri',
    fontSize: 44,
    fontWeight: FontWeight.w400,
    height: 1.9,
    color: AppColors.ink,
  );

  static const arabicLarge = TextStyle(
    fontFamily: 'Amiri',
    fontSize: 32,
    fontWeight: FontWeight.w400,
    height: 1.9,
    color: AppColors.ink,
  );

  static const arabicInline = TextStyle(
    fontFamily: 'Amiri',
    fontSize: 22,
    fontWeight: FontWeight.w400,
    height: 1.9,
    color: AppColors.ink,
  );

  // ─── Bengali heading (Noto Serif Bengali) ─────────
  static const bnHeading = TextStyle(
    fontFamily: 'NotoSerifBengali',
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  static const bnSubheading = TextStyle(
    fontFamily: 'NotoSerifBengali',
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  // ─── Bengali body (Noto Sans Bengali) ─────────────
  static const bnBody = TextStyle(
    fontFamily: 'NotoSansBengali',
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  static const bnCaption = TextStyle(
    fontFamily: 'NotoSansBengali',
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
    color: AppColors.inkSoft,
  );

  // ─── Numerals & UI (Inter fallback to system) ─────
  static const numeralDisplay = TextStyle(
    fontFamily: 'Inter',
    fontSize: 40,
    fontWeight: FontWeight.w700,
    color: AppColors.gold,
  );

  static const uiLabel = TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  // ─── Convenience modifiers ────────────────────────
  // Usage: AppTextStyles.bnHeading.colored(AppColors.teal)
}

/// Extension for quick color/weight overrides without creating new consts.
extension TextStyleX on TextStyle {
  TextStyle colored(Color c) => copyWith(color: c);
  TextStyle sized(double s) => copyWith(fontSize: s);
  TextStyle weighted(FontWeight w) => copyWith(fontWeight: w);
}