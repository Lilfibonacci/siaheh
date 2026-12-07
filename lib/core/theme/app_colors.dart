import 'package:flutter/material.dart';

/// Core 3-color brand palette built around `#0B0B0C` (Obsidian),
/// `#FFFFFF` (Pure White), and `#C6F432` (Electric Lime), paired with
/// toned semantic status colors for income, expenses, alerts, and transfers.
class AppColors {
  AppColors._();

  // ======================== BRAND TRIO ANCHORS ==============================
  static const Color obsidian = Color(0xFF0B0B0C);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color lime = Color(0xFFC6F432);

  /// High-contrast deep lime (~5.1:1) used only when lime text/icons sit
  /// directly on a white `#FFFFFF` surface without a lime pill fill.
  static const Color limeInkLight = Color(0xFF4D7C0F);

  // ======================== DARK MODE (`#0B0B0C` + `#FFFFFF`) ===============
  static const Color darkBackground = obsidian;
  static const Color darkSurface = Color(0xFF141416);
  static const Color darkSurfaceLight = Color(0xFF1D1D20);
  static const Color darkBorder = Color(0xFF28282C);
  static const Color darkTextPrimary = pureWhite;
  static const Color darkTextSecondary = Color(0xFFA1A1AA);
  static const Color darkTextMuted = Color(0xFF71717A);

  // ======================== LIGHT MODE (`#FFFFFF` + `#0B0B0C`) ==============
  static const Color lightBackground = Color(0xFFF4F5F7);
  static const Color lightSurface = pureWhite;
  static const Color lightSurfaceVariant = Color(0xFFEBECEF);
  static const Color lightBorder = Color(0xFFE2E4E9);
  static const Color lightTextPrimary = obsidian;
  static const Color lightTextSecondary = Color(0xFF52525B);
  static const Color lightTextMuted = Color(0xFF71717A);

  // ======================== SEMANTIC STATUS COLORS ==========================
  static const Color emeraldDark = Color(0xFF34D399);
  static const Color emeraldLight = Color(0xFF15803D);

  static const Color amberDark = Color(0xFFF59E0B);
  static const Color amberLight = Color(0xFFB45309);

  static const Color crimsonDark = Color(0xFFF87171);
  static const Color crimsonLight = Color(0xFFDC2626);

  static const Color transferDark = Color(0xFF60A5FA);
  static const Color transferLight = Color(0xFF2563EB);

  static Color accent(Brightness brightness) =>
      brightness == Brightness.dark ? lime : limeInkLight;

  static Color transfer(Brightness brightness) =>
      brightness == Brightness.dark ? transferDark : transferLight;

  static Color amber(Brightness brightness) =>
      brightness == Brightness.dark ? amberDark : amberLight;

  static Color textSecondary(Brightness brightness) =>
      brightness == Brightness.dark ? darkTextSecondary : lightTextSecondary;

  static Color textMuted(Brightness brightness) =>
      brightness == Brightness.dark ? darkTextMuted : lightTextMuted;

  /// Quiet specular hairline border for Liquid Glass surfaces.
  static Color hairline(Brightness brightness) => brightness == Brightness.dark
      ? pureWhite.withValues(alpha: 0.10)
      : obsidian.withValues(alpha: 0.08);
}
