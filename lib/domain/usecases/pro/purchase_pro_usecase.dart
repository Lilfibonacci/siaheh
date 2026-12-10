import 'package:siaheh/domain/entities/pro_entitlement.dart';
import 'package:siaheh/domain/entities/pro_purchase_result.dart';
import 'package:siaheh/domain/repositories/pro_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class PurchaseProUseCase implements PlainUseCase<ProPurchaseResult, ProPlan> {
  const PurchaseProUseCase(this._repository);

  final ProRepository _repository;

  @override
  Future<ProPurchaseResult> call(ProPlan params) =>
      _repository.purchase(params);
}
