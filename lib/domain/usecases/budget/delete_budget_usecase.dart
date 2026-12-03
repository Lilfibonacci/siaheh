import 'package:dartz/dartz.dart';
import 'package:siaheh/core/error/failure.dart';
import 'package:siaheh/domain/repositories/budget_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class DeleteBudgetUseCase implements UseCase<Unit, String> {
  const DeleteBudgetUseCase(this._repository);

  final BudgetRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String params) =>
      _repository.deleteBudget(params);
}
