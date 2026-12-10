import 'package:equatable/equatable.dart';

sealed class OnboardingEvent extends Equatable {
  const OnboardingEvent();

  @override
  List<Object?> get props => const [];
}

final class OnboardingCompleted extends OnboardingEvent {
  const OnboardingCompleted();
}

final class OnboardingResetRequested extends OnboardingEvent {
  const OnboardingResetRequested();
}
