import 'package:equatable/equatable.dart';
import 'package:siaheh/domain/entities/pro_entitlement.dart';

enum ProPurchaseStatus { purchased, restored, cancelled, storeUnavailable, error }

/// Outcome of an in-app purchase or purchase restoration flow.
class ProPurchaseResult extends Equatable {
  const ProPurchaseResult({
    required this.status,
    required this.entitlement,
    this.message,
  });

  final ProPurchaseStatus status;
  final ProEntitlement entitlement;
  final String? message;

  @override
  List<Object?> get props => [status, entitlement, message];
}
