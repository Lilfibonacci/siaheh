import 'package:equatable/equatable.dart';
import 'package:siaheh/domain/entities/financial_obligation.dart';

sealed class ObligationEvent extends Equatable {
  const ObligationEvent();

  @override
  List<Object?> get props => const [];
}

final class ObligationStarted extends ObligationEvent {
  const ObligationStarted();
}

final class ObligationsSaved extends ObligationEvent {
  const ObligationsSaved(this.items);

  final List<FinancialObligation> items;

  @override
  List<Object?> get props => [items];
}

final class ObligationPaidToggled extends ObligationEvent {
  const ObligationPaidToggled({
    required this.id,
    required this.isPaid,
    this.linkedTransactionId,
  });

  final String id;
  final bool isPaid;
  final String? linkedTransactionId;

  @override
  List<Object?> get props => [id, isPaid, linkedTransactionId];
}

final class ObligationDeleted extends ObligationEvent {
  const ObligationDeleted(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

final class ObligationGroupDeleted extends ObligationEvent {
  const ObligationGroupDeleted(this.groupId);

  final String groupId;

  @override
  List<Object?> get props => [groupId];
}
