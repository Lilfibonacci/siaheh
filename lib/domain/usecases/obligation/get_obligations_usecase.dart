import 'package:dartz/dartz.dart';
import 'package:siaheh/core/error/failure.dart';
import 'package:siaheh/domain/entities/financial_obligation.dart';
import 'package:siaheh/domain/repositories/obligation_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class GetObligationsUseCase
    implements UseCase<List<FinancialObligation>, NoParams> {
  const GetObligationsUseCase(this._repository);

  final ObligationRepository _repository;

  @override
  Future<Either<Failure, List<FinancialObligation>>> call(NoParams params) =>
      _repository.getObligations();
}
