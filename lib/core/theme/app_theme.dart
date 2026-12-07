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
  // Light Mode (Warm Paper)
  // ---------------------------------------------------------------------------
  static ThemeData get lightTheme {
    final Color hairline = AppColors.hairline(Brightness.light);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBackground,
      primaryColor: AppColors.goldLightTheme,
      fontFamily: AppFonts.family,
      textTheme: _buildPersianTextTheme(
        AppColors.lightTextPrimary,
        AppColors.lightTextSecondary,
      ),
      colorScheme: const ColorScheme.light(
        primary: AppColors.goldLightTheme,
        secondary: AppColors.emeraldLight,
        surface: AppColors.lightSurface,
        surfaceContainerHighest: AppColors.lightSurfaceVariant,
        error: AppColors.crimsonLight,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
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
        backgroundColor: Colors.white.withValues(alpha: 0.72),
        selectedColor: AppColors.goldLightTheme.withValues(alpha: 0.16),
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
          color: AppColors.goldLightTheme,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
          fontFamily: AppFonts.family,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.72),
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
            color: AppColors.goldLightTheme,
            width: 1.5,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: hairline, thickness: 1),
    );
  }

  // ---------------------------------------------------------------------------
  // Dark Mode (Warm Graphite)
  // ---------------------------------------------------------------------------
  static ThemeData get darkTheme {
    final Color hairline = AppColors.hairline(Brightness.dark);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBackground,
      primaryColor: AppColors.goldDarkTheme,
      fontFamily: AppFonts.family,
      textTheme: _buildPersianTextTheme(
        AppColors.darkTextPrimary,
        AppColors.darkTextSecondary,
      ),
      colorScheme: const ColorScheme.dark(
        primary: AppColors.goldDarkTheme,
        secondary: AppColors.emeraldDark,
        surface: AppColors.darkSurface,
        surfaceContainerHighest: AppColors.darkSurfaceLight,
        error: AppColors.crimsonDark,
        onPrimary: AppColors.darkBackground,
        onSecondary: AppColors.darkTextPrimary,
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
        backgroundColor: Colors.white.withValues(alpha: 0.06),
        selectedColor: AppColors.goldDarkTheme.withValues(alpha: 0.20),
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
          color: AppColors.goldDarkTheme,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
          fontFamily: AppFonts.family,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.06),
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
            color: AppColors.goldDarkTheme,
            width: 1.5,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: hairline, thickness: 1),
    );
  }
}
