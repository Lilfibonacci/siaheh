import 'package:equatable/equatable.dart';
import 'package:siaheh/domain/entities/pro_entitlement.dart';

sealed class ProEvent extends Equatable {
  const ProEvent();

  @override
  List<Object?> get props => const [];
}

final class ProPurchaseRequested extends ProEvent {
  const ProPurchaseRequested(this.plan);

  final ProPlan plan;

  @override
  List<Object?> get props => [plan];
}

final class ProRestoreRequested extends ProEvent {
  const ProRestoreRequested();
}

final class ProDebugOverrideRequested extends ProEvent {
  const ProDebugOverrideRequested(this.plan);

  final ProPlan? plan;

  @override
  List<Object?> get props => [plan];
}

final class ProFeedbackCleared extends ProEvent {
  const ProFeedbackCleared();
}
