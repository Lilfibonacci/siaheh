import 'package:dartz/dartz.dart';
import 'package:siaheh/core/error/failure.dart';
import 'package:siaheh/domain/entities/financial_obligation.dart';
import 'package:siaheh/domain/repositories/obligation_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class SaveObligationsUseCase
    implements UseCase<Unit, List<FinancialObligation>> {
  const SaveObligationsUseCase(this._repository);

  final ObligationRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(List<FinancialObligation> params) =>
      _repository.saveObligations(params);
}
