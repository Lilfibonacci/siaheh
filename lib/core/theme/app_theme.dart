import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_fonts.dart';

class AppTheme {
  AppTheme._();

  static TextTheme _buildPersianTextTheme(Color primary, Color secondary) {
    return TextTheme(
      headlineMedium: TextStyle(
        fontFamily: AppFonts.family,
        fontSize: 26,
        fontWeight: FontWeight.w700,
        height: 1.35,
        letterSpacing: 0,
        color: primary,
      ),
      headlineSmall: TextStyle(
        fontFamily: AppFonts.family,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.35,
        letterSpacing: 0,
        color: primary,
      ),
      titleLarge: TextStyle(
        fontFamily: AppFonts.family,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.35,
        letterSpacing: 0,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontFamily: AppFonts.family,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: 0,
        color: primary,
      ),
      titleSmall: TextStyle(
        fontFamily: AppFonts.family,
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.45,
        letterSpacing: 0,
        color: primary,
      ),
      bodyLarge: TextStyle(
        fontFamily: AppFonts.family,
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.6,
        letterSpacing: 0,
        color: primary,
      ),
      bodyMedium: TextStyle(
        fontFamily: AppFonts.family,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.6,
        letterSpacing: 0,
        color: primary,
      ),
      bodySmall: TextStyle(
        fontFamily: AppFonts.family,
        fontSize: 13,
        fontWeight: FontWeight.w300,
        height: 1.55,
        letterSpacing: 0,
        color: secondary,
      ),
      labelLarge: TextStyle(
        fontFamily: AppFonts.family,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.4,
        letterSpacing: 0,
        color: primary,
      ),
      labelMedium: TextStyle(
        fontFamily: AppFonts.family,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.35,
        letterSpacing: 0,
        color: primary,
      ),
      labelSmall: TextStyle(
        fontFamily: AppFonts.family,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.35,
        letterSpacing: 0,
        color: secondary,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Light Mode (`#FFFFFF` glass + `#0B0B0C` ink + `#C6F432` accent)
  // ---------------------------------------------------------------------------
  static ThemeData get lightTheme {
    final Color hairline = AppColors.hairline(Brightness.light);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBackground,
      primaryColor: AppColors.limeInkLight,
      fontFamily: AppFonts.family,
      textTheme: _buildPersianTextTheme(
        AppColors.lightTextPrimary,
        AppColors.lightTextSecondary,
      ),
      colorScheme: const ColorScheme.light(
        primary: AppColors.limeInkLight,
        secondary: AppColors.emeraldLight,
        surface: AppColors.lightSurface,
        surfaceContainerHighest: AppColors.lightSurfaceVariant,
        error: AppColors.crimsonLight,
        onPrimary: AppColors.pureWhite,
        onSecondary: AppColors.pureWhite,
        onSurface: AppColors.lightTextPrimary,
        outline: AppColors.lightBorder,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.lightTextPrimary),
        titleTextStyle: TextStyle(
          color: AppColors.lightTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          height: 1.35,
          letterSpacing: 0,
          fontFamily: AppFonts.family,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: hairline, width: 1),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.pureWhite.withValues(alpha: 0.78),
        selectedColor: AppColors.lime.withValues(alpha: 0.36),
        side: BorderSide(color: hairline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: const TextStyle(
          color: AppColors.lightTextPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
          fontFamily: AppFonts.family,
        ),
        secondaryLabelStyle: const TextStyle(
          color: AppColors.obsidian,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
          fontFamily: AppFonts.family,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.pureWhite.withValues(alpha: 0.78),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.limeInkLight,
            width: 1.5,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: hairline, thickness: 1),
    );
  }

  // ---------------------------------------------------------------------------
  // Dark Mode (`#0B0B0C` obsidian + `#FFFFFF` text + `#C6F432` lime)
  // ---------------------------------------------------------------------------
  static ThemeData get darkTheme {
    final Color hairline = AppColors.hairline(Brightness.dark);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBackground,
      primaryColor: AppColors.lime,
      fontFamily: AppFonts.family,
      textTheme: _buildPersianTextTheme(
        AppColors.darkTextPrimary,
        AppColors.darkTextSecondary,
      ),
      colorScheme: const ColorScheme.dark(
        primary: AppColors.lime,
        secondary: AppColors.emeraldDark,
        surface: AppColors.darkSurface,
        surfaceContainerHighest: AppColors.darkSurfaceLight,
        error: AppColors.crimsonDark,
        onPrimary: AppColors.obsidian,
        onSecondary: AppColors.obsidian,
        onSurface: AppColors.darkTextPrimary,
        outline: AppColors.darkBorder,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.darkTextPrimary),
        titleTextStyle: TextStyle(
          color: AppColors.darkTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          height: 1.35,
          letterSpacing: 0,
          fontFamily: AppFonts.family,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: hairline, width: 1),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.pureWhite.withValues(alpha: 0.06),
        selectedColor: AppColors.lime.withValues(alpha: 0.22),
        side: BorderSide(color: hairline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: const TextStyle(
          color: AppColors.darkTextPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
          fontFamily: AppFonts.family,
        ),
        secondaryLabelStyle: const TextStyle(
          color: AppColors.lime,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
          fontFamily: AppFonts.family,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.pureWhite.withValues(alpha: 0.06),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lime, width: 1.5),
        ),
      ),
      dividerTheme: DividerThemeData(color: hairline, thickness: 1),
    );
  }
}
