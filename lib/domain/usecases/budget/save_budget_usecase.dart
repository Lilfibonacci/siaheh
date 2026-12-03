import 'package:dartz/dartz.dart';
import 'package:siaheh/core/error/failure.dart';
import 'package:siaheh/domain/entities/category_budget.dart';
import 'package:siaheh/domain/repositories/budget_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class SaveBudgetUseCase implements UseCase<Unit, CategoryBudget> {
  const SaveBudgetUseCase(this._repository);

  final BudgetRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(CategoryBudget params) =>
      _repository.saveBudget(params);
}
