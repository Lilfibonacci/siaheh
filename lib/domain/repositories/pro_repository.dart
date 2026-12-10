import 'package:siaheh/domain/entities/pro_entitlement.dart';
import 'package:siaheh/domain/entities/pro_purchase_result.dart';

abstract interface class ProRepository {
  ProEntitlement getEntitlement();
  Future<ProPurchaseResult> purchase(ProPlan plan);
  Future<ProPurchaseResult> restorePurchases();
  Future<ProEntitlement> setDebugOverride(ProPlan? plan);
}
