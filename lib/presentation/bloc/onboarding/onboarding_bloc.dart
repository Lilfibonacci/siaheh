import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:siaheh/domain/usecases/onboarding/get_onboarding_completed_usecase.dart';
import 'package:siaheh/domain/usecases/onboarding/set_onboarding_completed_usecase.dart';
import 'package:siaheh/domain/usecases/usecase.dart';
import 'package:siaheh/presentation/bloc/onboarding/onboarding_event.dart';
import 'package:siaheh/presentation/bloc/onboarding/onboarding_state.dart';

export 'onboarding_event.dart';
export 'onboarding_state.dart';

/// Standard [Bloc] managing first-launch walkthrough completion status.
class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc({
    GetOnboardingCompletedUseCase? getOnboardingCompleted,
    this._setOnboardingCompleted,
    bool? initialCompleted,
  }) : super(
         OnboardingState(
           isCompleted:
               initialCompleted ??
               (getOnboardingCompleted?.call(const NoParams()) ?? false),
         ),
       ) {
    on<OnboardingCompleted>(_onCompleted);
    on<OnboardingResetRequested>(_onResetRequested);
  }

  final SetOnboardingCompletedUseCase? _setOnboardingCompleted;

  Future<void> _onCompleted(
    OnboardingCompleted event,
    Emitter<OnboardingState> emit,
  ) async {
    if (!state.isCompleted) {
      emit(const OnboardingState(isCompleted: true));
    }
    await _setOnboardingCompleted?.call(true);
  }

  Future<void> _onResetRequested(
    OnboardingResetRequested event,
    Emitter<OnboardingState> emit,
  ) async {
    if (state.isCompleted) {
      emit(const OnboardingState(isCompleted: false));
    }
    await _setOnboardingCompleted?.call(false);
  }
}
