import 'package:flutter/material.dart';

/// Unified neutral warm-graphite (dark) and warm-paper (light) color ramps
/// paired with a single brass-gold accent and toned semantic status colors.
class AppColors {
  AppColors._();

  // ======================== DARK MODE (WARM GRAPHITE) ========================
  static const Color darkBackground = Color(0xFF111110);
  static const Color darkSurface = Color(0xFF181715);
  static const Color darkSurfaceLight = Color(0xFF23211E);
  static const Color darkBorder = Color(0xFF2B2926);
  static const Color darkTextPrimary = Color(0xFFEEECE7);
  static const Color darkTextSecondary = Color(0xFFA6A198);
  static const Color darkTextMuted = Color(0xFF837E75);

  // ======================== LIGHT MODE (WARM PAPER) ==========================
  static const Color lightBackground = Color(0xFFF7F4EE);
  static const Color lightSurface = Color(0xFFFDFBF7);
  static const Color lightSurfaceVariant = Color(0xFFEFEAE0);
  static const Color lightBorder = Color(0xFFE4DDD1);
  static const Color lightTextPrimary = Color(0xFF1B1916);
  static const Color lightTextSecondary = Color(0xFF5D564C);
  static const Color lightTextMuted = Color(0xFF7B7367);

  // ======================== BRAND ACCENT & SEMANTIC ==========================
  static const Color goldDarkTheme = Color(0xFFD6B254);
  static const Color goldLightTheme = Color(0xFF9F7418);

  static const Color emeraldDark = Color(0xFF4CC38A);
  static const Color emeraldLight = Color(0xFF15803D);

  static const Color amberDark = Color(0xFFE5A43B);
  static const Color amberLight = Color(0xFFB45309);

  static const Color crimsonDark = Color(0xFFE55353);
  static const Color crimsonLight = Color(0xFFDC2626);

  static const Color transferDark = Color(0xFF60A5FA);
  static const Color transferLight = Color(0xFF2563EB);

  static Color transfer(Brightness brightness) =>
      brightness == Brightness.dark ? transferDark : transferLight;

  static Color amber(Brightness brightness) =>
      brightness == Brightness.dark ? amberDark : amberLight;

  static Color textSecondary(Brightness brightness) =>
      brightness == Brightness.dark ? darkTextSecondary : lightTextSecondary;

  static Color textMuted(Brightness brightness) =>
      brightness == Brightness.dark ? darkTextMuted : lightTextMuted;

  /// Quiet hairline border using primary text at 8% opacity.
  static Color hairline(Brightness brightness) =>
      (brightness == Brightness.dark ? darkTextPrimary : lightTextPrimary)
          .withValues(alpha: 0.08);
}
