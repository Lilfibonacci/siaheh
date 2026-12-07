import 'dart:ui';

/// Single source of truth for app typography and numeric figure features.
class AppFonts {
  AppFonts._();

  /// Persian "Morabba" (مربع) family, registered in `pubspec.yaml`.
  static const String family = 'Morabba';

  /// Uniform-width numerals for aligned columns, totals, and percentages.
  static const List<FontFeature> tabularNumbers = [
    FontFeature.tabularFigures(),
  ];
}
