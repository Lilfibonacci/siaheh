import 'package:flutter/services.dart';
import 'package:siaheh/data/datasources/pro_billing_data_source.dart';
import 'package:siaheh/domain/entities/pro_entitlement.dart';
import 'package:siaheh/domain/entities/pro_purchase_result.dart';

/// Platform billing bridge for Cafe Bazaar / Myket in-app billing via
/// `com.example.siaheh/billing` (IPC/AIDL without needing INTERNET permission).
class ProBillingDataSourceImpl implements ProBillingDataSource {
  static const MethodChannel _channel = MethodChannel(
    'com.example.siaheh/billing',
  );

  @override
  Future<ProPurchaseResult> purchase(ProPlan plan) async {
    try {
      final Map<dynamic, dynamic>? raw = await _channel
          .invokeMapMethod<dynamic, dynamic>('purchase', {
            'sku': plan.sku,
            'isSubscription': plan == ProPlan.annual,
          });
      return _parseResult(raw, fallbackPlan: plan);
    } on MissingPluginException {
      return const ProPurchaseResult(
        status: ProPurchaseStatus.storeUnavailable,
        entitlement: ProEntitlement.free,
        message: 'درگاه پرداخت بازار/مایکت هنوز پیکربندی نشده است',
      );
    } on PlatformException catch (e) {
      return ProPurchaseResult(
        status: ProPurchaseStatus.error,
        entitlement: ProEntitlement.free,
        message: e.message ?? 'خطا در برقراری ارتباط با مارکت',
      );
    }
  }

  @override
  Future<ProPurchaseResult> restorePurchases() async {
    try {
      final Map<dynamic, dynamic>? raw = await _channel
          .invokeMapMethod<dynamic, dynamic>('restorePurchases');
      return _parseResult(raw);
    } on MissingPluginException {
      return const ProPurchaseResult(
        status: ProPurchaseStatus.storeUnavailable,
        entitlement: ProEntitlement.free,
        message: 'درگاه پرداخت بازار/مایکت هنوز پیکربندی نشده است',
      );
    } on PlatformException catch (e) {
      return ProPurchaseResult(
        status: ProPurchaseStatus.error,
        entitlement: ProEntitlement.free,
        message: e.message ?? 'خطا در بازیابی خرید قبلی',
      );
    }
  }

  ProPurchaseResult _parseResult(
    Map<dynamic, dynamic>? raw, {
    ProPlan? fallbackPlan,
  }) {
    if (raw == null) {
      return const ProPurchaseResult(
        status: ProPurchaseStatus.storeUnavailable,
        entitlement: ProEntitlement.free,
        message: 'پاسخی از مارکت دریافت نشد',
      );
    }

    final String statusName = (raw['status'] as String?) ?? 'storeUnavailable';
    final ProPurchaseStatus status = ProPurchaseStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => ProPurchaseStatus.storeUnavailable,
    );
    final String? message = raw['message'] as String?;

    if (status != ProPurchaseStatus.purchased &&
        status != ProPurchaseStatus.restored) {
      return ProPurchaseResult(
        status: status,
        entitlement: ProEntitlement.free,
        message: message,
      );
    }

    final String? planName = raw['plan'] as String?;
    final ProPlan? plan =
        ProPlan.values.cast<ProPlan?>().firstWhere(
          (p) => p?.name == planName || p?.sku == planName,
          orElse: () => null,
        ) ??
        fallbackPlan;

    final String? sourceName = raw['source'] as String?;
    final ProActivationSource source = ProActivationSource.values.firstWhere(
      (s) => s.name == sourceName,
      orElse: () => ProActivationSource.bazaar,
    );

    final int? expiresAtMs = (raw['expiresAtMs'] as num?)?.toInt();
    final DateTime now = DateTime.now();
    final DateTime? expiresAt = expiresAtMs != null
        ? DateTime.fromMillisecondsSinceEpoch(expiresAtMs)
        : (plan == ProPlan.annual
              ? now.add(const Duration(days: 365))
              : null);

    return ProPurchaseResult(
      status: status,
      entitlement: ProEntitlement(
        isPro: true,
        plan: plan,
        source: source,
        activatedAt: now,
        expiresAt: expiresAt,
      ),
      message: message,
    );
  }
}
