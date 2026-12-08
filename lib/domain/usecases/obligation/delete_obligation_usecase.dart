import 'package:dartz/dartz.dart';
import 'package:siaheh/core/error/failure.dart';
import 'package:siaheh/domain/repositories/obligation_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class DeleteObligationUseCase implements UseCase<Unit, String> {
  const DeleteObligationUseCase(this._repository);

  final ObligationRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String id) =>
      _repository.deleteObligation(id);
}
