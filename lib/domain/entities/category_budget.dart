import 'package:equatable/equatable.dart';

/// Monthly spending limit defined by the user for a single expense category
/// or for overall monthly expenses ([overallCategoryKey]).
class CategoryBudget extends Equatable {
  const CategoryBudget({
    required this.categoryId,
    required this.limitRial,
    required this.updatedAt,
  });

  /// Sentinel [categoryId] representing the optional overall monthly spending cap.
  static const String overallCategoryKey = '__overall__';

  /// Threshold ratio (80%) at which the UI raises a budget warning.
  static const double warningThreshold = 0.80;

  /// Threshold ratio (100%) at which the monthly budget is exceeded.
  static const double exceededThreshold = 1.0;

  /// Persian category name (built-in or custom) or [overallCategoryKey].
  final String categoryId;

  /// Positive monthly spending limit stored in Rials.
  final int limitRial;

  /// Last modification timestamp.
  final DateTime updatedAt;

  bool get isOverall => categoryId == overallCategoryKey;

  CategoryBudget copyWith({
    String? categoryId,
    int? limitRial,
    DateTime? updatedAt,
  }) => CategoryBudget(
    categoryId: categoryId ?? this.categoryId,
    limitRial: limitRial ?? this.limitRial,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  List<Object?> get props => [categoryId, limitRial, updatedAt];
}
