import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Light mode
  static const parchment       = Color(0xFFF6EEDC);
  static const parchmentDeep   = Color(0xFFECDFC0);
  static const parchmentBright = Color(0xFFFFFDF7);
  static const ink             = Color(0xFF221F1A);
  static const inkSoft         = Color(0xFF4A453C);
  static const teal            = Color(0xFF14534C);
  static const tealDeep        = Color(0xFF0B2B27);
  static const gold            = Color(0xFFB8862F);
  // Text-safe gold (light mode only; dark mode reuses darkGold). Brand gold
  // measures 2.80:1 on the parchment page and 3.18:1 on cards — fine for
  // fills/borders/icons, not for text. This is 4.63:1 on parchment, 5.26:1
  // on parchmentBright.
  static const goldText        = Color(0xFF8A6420);
  static const goldLight       = Color(0xFFD9AE5C);
  static const rubric          = Color(0xFFA63446);
  static const sage            = Color(0xFF6B8F71);

  // Dark mode
  static const darkBg          = Color(0xFF121A18);
  static const darkSurface     = Color(0xFF1C2624);
  static const darkElevated    = Color(0xFF243230);
  static const darkTextPri     = Color(0xFFEDE4CE);
  static const darkTextSec     = Color(0xFFB5AC97);
  static const darkTeal        = Color(0xFF3D8A80);
  static const darkGold        = Color(0xFFD9AE5C);
  static const darkRubric      = Color(0xFFC9556A);
  // tealDeep's dark counterpart (Sprint 7.4 — tealDeep itself was flagged
  // back in Sprint 4.1 as having no dark variant; reusing it unchanged
  // measured at 1.03:1 against darkSurface, effectively invisible). Picked
  // for readable contrast: 5.57:1 on darkSurface, 6.35:1 on darkBg — clears
  // the 4.5:1 body-text floor on both, while staying visibly more muted
  // than the brighter, more saturated darkTeal (its role is a quiet
  // secondary accent, not the primary one).
  static const darkTealDeep    = Color(0xFF5BA89D);
}
