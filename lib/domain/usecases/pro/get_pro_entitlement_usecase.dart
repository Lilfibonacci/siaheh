import 'package:siaheh/domain/entities/pro_entitlement.dart';
import 'package:siaheh/domain/repositories/pro_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class GetProEntitlementUseCase implements SyncUseCase<ProEntitlement, NoParams> {
  const GetProEntitlementUseCase(this._repository);

  final ProRepository _repository;

  @override
  ProEntitlement call(NoParams params) => _repository.getEntitlement();
}
