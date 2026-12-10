import 'package:siaheh/domain/entities/pro_purchase_result.dart';
import 'package:siaheh/domain/repositories/pro_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class RestoreProPurchasesUseCase
    implements PlainUseCase<ProPurchaseResult, NoParams> {
  const RestoreProPurchasesUseCase(this._repository);

  final ProRepository _repository;

  @override
  Future<ProPurchaseResult> call(NoParams params) =>
      _repository.restorePurchases();
}
