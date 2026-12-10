import 'package:equatable/equatable.dart';

/// Features gated behind Siaheh Pro.
enum ProFeature {
  unlimitedObligations,
  monthlyComparison,
  homeWidgetQuickAdd,
  excelExport,
}

/// Supported monetization plans in Cafe Bazaar / Myket IAB.
enum ProPlan {
  annual('siaheh_pro_annual'),
  lifetime('siaheh_pro_lifetime');

  const ProPlan(this.sku);

  final String sku;
}

/// How an active Pro entitlement was granted locally.
enum ProActivationSource { none, bazaar, myket, debugPreview }

/// Immutable snapshot of the user's Siaheh Pro entitlement.
class ProEntitlement extends Equatable {
  const ProEntitlement({
    required this.isPro,
    this.plan,
    this.source = ProActivationSource.none,
    this.activatedAt,
    this.expiresAt,
  });

  static const int freeObligationLimit = 2;

  static const ProEntitlement free = ProEntitlement(isPro: false);

  final bool isPro;
  final ProPlan? plan;
  final ProActivationSource source;
  final DateTime? activatedAt;
  final DateTime? expiresAt;

  /// Returns `true` when [isPro] is enabled and any expiration date has not
  /// elapsed at [now].
  bool isActiveAt(DateTime now) =>
      isPro && (expiresAt == null || expiresAt!.isAfter(now));

  bool get isActive => isActiveAt(DateTime.now());

  bool hasAccess(ProFeature feature, {DateTime? now}) =>
      isActiveAt(now ?? DateTime.now());

  /// Free users may keep up to [freeObligationLimit] active single obligations.
  /// Multi-month installment series and additional commitments require Pro.
  bool canCreateObligations({
    required int currentUnpaidCount,
    required int newCount,
    DateTime? now,
  }) {
    if (isActiveAt(now ?? DateTime.now())) return true;
    return newCount == 1 && currentUnpaidCount < freeObligationLimit;
  }

  ProEntitlement copyWith({
    bool? isPro,
    ProPlan? plan,
    ProActivationSource? source,
    DateTime? activatedAt,
    DateTime? expiresAt,
    bool clearPlan = false,
    bool clearDates = false,
  }) => ProEntitlement(
    isPro: isPro ?? this.isPro,
    plan: clearPlan ? null : (plan ?? this.plan),
    source: source ?? this.source,
    activatedAt: clearDates ? null : (activatedAt ?? this.activatedAt),
    expiresAt: clearDates ? null : (expiresAt ?? this.expiresAt),
  );

  @override
  List<Object?> get props => [isPro, plan, source, activatedAt, expiresAt];
}
