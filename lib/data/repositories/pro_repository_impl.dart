import 'package:siaheh/data/datasources/pro_billing_data_source.dart';
import 'package:siaheh/data/datasources/pro_local_data_source.dart';
import 'package:siaheh/domain/entities/pro_entitlement.dart';
import 'package:siaheh/domain/entities/pro_purchase_result.dart';
import 'package:siaheh/domain/repositories/pro_repository.dart';

class ProRepositoryImpl implements ProRepository {
  const ProRepositoryImpl(this._localDataSource, this._billingDataSource);

  final ProLocalDataSource _localDataSource;
  final ProBillingDataSource _billingDataSource;

  @override
  ProEntitlement getEntitlement() => _localDataSource.getEntitlement();

  @override
  Future<ProPurchaseResult> purchase(ProPlan plan) async {
    final ProPurchaseResult result = await _billingDataSource.purchase(plan);
    if (result.entitlement.isActive) {
      await _localDataSource.saveEntitlement(result.entitlement);
    }
    return result;
  }

  @override
  Future<ProPurchaseResult> restorePurchases() async {
    final ProPurchaseResult result = await _billingDataSource
        .restorePurchases();
    if (result.entitlement.isActive) {
      await _localDataSource.saveEntitlement(result.entitlement);
    }
    return result;
  }

  @override
  Future<ProEntitlement> setDebugOverride(ProPlan? plan) async {
    final ProEntitlement next;
    if (plan == null) {
      next = ProEntitlement.free;
    } else {
      final DateTime now = DateTime.now();
      next = ProEntitlement(
        isPro: true,
        plan: plan,
        source: ProActivationSource.debugPreview,
        activatedAt: now,
        expiresAt: plan == ProPlan.annual
            ? now.add(const Duration(days: 365))
            : null,
      );
    }
    await _localDataSource.saveEntitlement(next);
    return next;
  }
}
