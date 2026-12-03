import 'package:dartz/dartz.dart';
import 'package:siaheh/core/error/failure.dart';
import 'package:siaheh/domain/entities/category_budget.dart';
import 'package:siaheh/domain/repositories/budget_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class GetBudgetsUseCase implements UseCase<List<CategoryBudget>, NoParams> {
  const GetBudgetsUseCase(this._repository);

  final BudgetRepository _repository;

  @override
  Future<Either<Failure, List<CategoryBudget>>> call(NoParams params) =>
      _repository.getBudgets();
}
