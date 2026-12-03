import 'package:equatable/equatable.dart';
import 'package:siaheh/domain/entities/category_budget.dart';

final class BudgetState extends Equatable {
  const BudgetState({
    this.budgets = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<CategoryBudget> budgets;
  final bool isLoading;
  final String? errorMessage;

  CategoryBudget? budgetFor(String categoryId) {
    for (final b in budgets) {
      if (b.categoryId == categoryId) return b;
    }
    return null;
  }

  BudgetState copyWith({
    List<CategoryBudget>? budgets,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) => BudgetState(
    budgets: budgets ?? this.budgets,
    isLoading: isLoading ?? this.isLoading,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  );

  @override
  List<Object?> get props => [budgets, isLoading, errorMessage];
}
