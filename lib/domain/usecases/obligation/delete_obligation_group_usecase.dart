import 'package:dartz/dartz.dart';
import 'package:siaheh/core/error/failure.dart';
import 'package:siaheh/domain/repositories/obligation_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class DeleteObligationGroupUseCase implements UseCase<Unit, String> {
  const DeleteObligationGroupUseCase(this._repository);

  final ObligationRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String groupId) =>
      _repository.deleteObligationGroup(groupId);
}
