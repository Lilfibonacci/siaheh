import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:siaheh/data/datasources/pro_local_data_source.dart';
import 'package:siaheh/domain/entities/pro_entitlement.dart';

/// Hive-backed local cache for [ProEntitlement].
///
/// Shares the `sync_meta` box so entitlement checks remain synchronous and
/// 100% offline at app startup.
class ProLocalDataSourceImpl implements ProLocalDataSource {
  ProLocalDataSourceImpl(this._metaBox);

  static const String _entitlementKey = 'pro_entitlement_v1';

  final Box<dynamic> _metaBox;

  @override
  ProEntitlement getEntitlement() {
    final raw = _metaBox.get(_entitlementKey);
    if (raw is! Map) return ProEntitlement.free;
    final bool isPro = raw['isPro'] == true;
    if (!isPro) return ProEntitlement.free;

    final String? planName = raw['plan'] as String?;
    final ProPlan? plan = ProPlan.values.cast<ProPlan?>().firstWhere(
      (p) => p?.name == planName,
      orElse: () => null,
    );

    final String? sourceName = raw['source'] as String?;
    final ProActivationSource source = ProActivationSource.values.firstWhere(
      (s) => s.name == sourceName,
      orElse: () => ProActivationSource.none,
    );

    final int? activatedAtMs = (raw['activatedAtMs'] as num?)?.toInt();
    final int? expiresAtMs = (raw['expiresAtMs'] as num?)?.toInt();

    return ProEntitlement(
      isPro: true,
      plan: plan,
      source: source,
      activatedAt: activatedAtMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(activatedAtMs),
      expiresAt: expiresAtMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(expiresAtMs),
    );
  }

  @override
  Future<void> saveEntitlement(ProEntitlement entitlement) {
    if (!entitlement.isPro) {
      return _metaBox.delete(_entitlementKey);
    }
    return _metaBox.put(_entitlementKey, {
      'isPro': entitlement.isPro,
      'plan': entitlement.plan?.name,
      'source': entitlement.source.name,
      'activatedAtMs': entitlement.activatedAt?.millisecondsSinceEpoch,
      'expiresAtMs': entitlement.expiresAt?.millisecondsSinceEpoch,
    });
  }
}
