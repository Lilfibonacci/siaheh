import 'package:siaheh/domain/entities/pro_entitlement.dart';
import 'package:siaheh/domain/repositories/pro_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class SetDebugProOverrideUseCase
    implements PlainUseCase<ProEntitlement, ProPlan?> {
  const SetDebugProOverrideUseCase(this._repository);

  final ProRepository _repository;

  @override
  Future<ProEntitlement> call(ProPlan? params) =>
      _repository.setDebugOverride(params);
}
