import 'package:equatable/equatable.dart';

sealed class BudgetEvent extends Equatable {
  const BudgetEvent();

  @override
  List<Object?> get props => const [];
}

/// Loads saved monthly budgets from offline storage.
final class BudgetStarted extends BudgetEvent {
  const BudgetStarted();
}

/// Creates or updates a recurring monthly budget limit for [categoryId].
final class BudgetSaved extends BudgetEvent {
  const BudgetSaved({required this.categoryId, required this.limitRial});

  final String categoryId;
  final int limitRial;

  @override
  List<Object?> get props => [categoryId, limitRial];
}

/// Removes the monthly budget for [categoryId].
final class BudgetDeleted extends BudgetEvent {
  const BudgetDeleted(this.categoryId);

  final String categoryId;

  @override
  List<Object?> get props => [categoryId];
}
