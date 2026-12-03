import 'package:dartz/dartz.dart';
import 'package:siaheh/core/error/failure.dart';
import 'package:siaheh/domain/entities/category_budget.dart';

/// Offline persistence contract for recurring monthly category & overall budgets.
abstract interface class BudgetRepository {
  Future<Either<Failure, List<CategoryBudget>>> getBudgets();

  Future<Either<Failure, Unit>> saveBudget(CategoryBudget budget);

  Future<Either<Failure, Unit>> deleteBudget(String categoryId);
}
