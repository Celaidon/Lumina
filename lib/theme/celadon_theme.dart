import 'package:flutter/material.dart';

// ─── THEME TOKENS ────────────────────────────────────────────────────────────

class CeladonColors {
  static const cream        = Color(0xFFF7F3E9);
  static const inkBrown     = Color(0xFF2C2416);
  static const sage         = Color(0xFF7C9A7E);
  static const terracotta   = Color(0xFFD4956A);
  static const mutedSage    = Color(0xFFB8C4BB);
  static const pageWhite    = Color(0xFFFEFCF7);
  static const ruleLine     = Color(0xFFE2DDD1);
  static const softShadow   = Color(0x14000000);
  static const sageLight    = Color(0xFFE8F0E9);
  static const terracottaLight = Color(0xFFFAEDE4);
  // Calendar warm palette (matches reference)
  static const calBrown     = Color(0xFF6B4423);
  static const calBrownDark = Color(0xFF4A2E14);
  static const calCream     = Color(0xFFD4B896);
  static const calSurface   = Color(0xFF7A4F2D);
}

// ─── THEME-AWARE COLOR TOKENS ────────────────────────────────────────────────
// Use `context.ct` to get the right palette for current brightness.
// This keeps CeladonColors (const) for legacy use in const contexts.

class CeladonTheme {
  final Color bg;          // scaffold / page background
  final Color surface;     // card / panel surface
  final Color surfaceAlt;  // slightly elevated surface (nav bar etc.)
  final Color border;      // dividers and rule lines
  final Color textPrimary; // main body text
  final Color textSecondary; // captions, labels
  final Color sage;        // accent green
  final Color sageLight;   // light sage chip / badge background
  final Color terracotta;  // orange accent
  final Color terracottaLight; // light terracotta chip background
  final Color shadow;      // box shadow color

  const CeladonTheme._({
    required this.bg, required this.surface, required this.surfaceAlt,
    required this.border, required this.textPrimary, required this.textSecondary,
    required this.sage, required this.sageLight,
    required this.terracotta, required this.terracottaLight,
    required this.shadow,
  });

  static const light = CeladonTheme._(
    bg:               Color(0xFFF7F3E9),
    surface:          Color(0xFFFEFCF7),
    surfaceAlt:       Color(0xFFFEFCF7),
    border:           Color(0xFFE2DDD1),
    textPrimary:      Color(0xFF2C2416),
    textSecondary:    Color(0xFFB8C4BB),
    sage:             Color(0xFF7C9A7E),
    sageLight:        Color(0xFFE8F0E9),
    terracotta:       Color(0xFFD4956A),
    terracottaLight:  Color(0xFFFAEDE4),
    shadow:           Color(0x14000000),
  );

  static const dark = CeladonTheme._(
    bg:               Color(0xFF1A1610),
    surface:          Color(0xFF252016),
    surfaceAlt:       Color(0xFF2E2820),
    border:           Color(0xFF3A342A),
    textPrimary:      Color(0xFFEDE8DF),
    textSecondary:    Color(0xFF8A9490),
    sage:             Color(0xFF8FB491),
    sageLight:        Color(0xFF232E24),
    terracotta:       Color(0xFFD4956A),
    terracottaLight:  Color(0xFF2E2018),
    shadow:           Color(0x40000000),
  );
}

extension CeladonThemeExt on BuildContext {
  CeladonTheme get ct =>
      Theme.of(this).brightness == Brightness.dark ? CeladonTheme.dark : CeladonTheme.light;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
