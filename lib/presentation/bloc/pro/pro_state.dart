import 'package:equatable/equatable.dart';
import 'package:siaheh/domain/entities/pro_entitlement.dart';

class ProState extends Equatable {
  const ProState({
    this.entitlement = ProEntitlement.free,
    this.isBusy = false,
    this.feedbackMessage,
    this.feedbackVersion = 0,
  });

  final ProEntitlement entitlement;
  final bool isBusy;
  final String? feedbackMessage;
  final int feedbackVersion;

  bool get isPro => entitlement.isActive;

  bool hasFeature(ProFeature feature) => entitlement.hasAccess(feature);

  bool canCreateObligations({
    required int currentUnpaidCount,
    required int newCount,
  }) => entitlement.canCreateObligations(
    currentUnpaidCount: currentUnpaidCount,
    newCount: newCount,
  );

  ProState copyWith({
    ProEntitlement? entitlement,
    bool? isBusy,
    String? feedbackMessage,
    bool clearFeedback = false,
    int? feedbackVersion,
  }) => ProState(
    entitlement: entitlement ?? this.entitlement,
    isBusy: isBusy ?? this.isBusy,
    feedbackMessage: clearFeedback
        ? null
        : (feedbackMessage ?? this.feedbackMessage),
    feedbackVersion: feedbackVersion ?? this.feedbackVersion,
  );

  @override
  List<Object?> get props => [
    entitlement,
    isBusy,
    feedbackMessage,
    feedbackVersion,
  ];
}
