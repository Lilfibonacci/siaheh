import 'package:equatable/equatable.dart';

class OnboardingState extends Equatable {
  const OnboardingState({required this.isCompleted});

  final bool isCompleted;

  OnboardingState copyWith({bool? isCompleted}) =>
      OnboardingState(isCompleted: isCompleted ?? this.isCompleted);

  @override
  List<Object?> get props => [isCompleted];
}
