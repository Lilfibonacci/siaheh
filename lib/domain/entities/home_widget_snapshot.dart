import 'package:equatable/equatable.dart';

/// Immutable display snapshot mirrored to the Android Home Screen widget
/// (`AppWidgetProvider`) so it stays synchronized with app theme, privacy mode,
/// balance, Safe-to-Spend, and monthly spending.
class HomeWidgetSnapshot extends Equatable {
  const HomeWidgetSnapshot({
    required this.totalBalanceLabel,
    required this.monthExpenseLabel,
    required this.safeToSpendLabel,
    required this.monthLabel,
    required this.themeMode,
    required this.hideAmounts,
    this.isPro = false,
  });

  final String totalBalanceLabel;
  final String monthExpenseLabel;
  final String safeToSpendLabel;
  final String monthLabel;
  final String themeMode;
  final bool hideAmounts;
  final bool isPro;

  @override
  List<Object?> get props => [
    totalBalanceLabel,
    monthExpenseLabel,
    safeToSpendLabel,
    monthLabel,
    themeMode,
    hideAmounts,
    isPro,
  ];
}
