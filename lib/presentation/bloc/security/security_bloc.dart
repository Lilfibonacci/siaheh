import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:siaheh/domain/usecases/security/authenticate_user_usecase.dart';
import 'package:siaheh/domain/usecases/security/can_authenticate_usecase.dart';
import 'package:siaheh/domain/usecases/security/get_app_lock_enabled_usecase.dart';
import 'package:siaheh/domain/usecases/security/get_privacy_mode_enabled_usecase.dart';
import 'package:siaheh/domain/usecases/security/set_app_lock_enabled_usecase.dart';
import 'package:siaheh/domain/usecases/security/set_privacy_mode_enabled_usecase.dart';
import 'package:siaheh/domain/usecases/usecase.dart';
import 'package:siaheh/presentation/bloc/security/security_event.dart';
import 'package:siaheh/presentation/bloc/security/security_state.dart';

export 'security_event.dart';
export 'security_state.dart';

/// Standard [Bloc] managing local biometric / device-credential app lock.
class SecurityBloc extends Bloc<SecurityEvent, SecurityState> {
  SecurityBloc({
    GetAppLockEnabledUseCase? getAppLockEnabled,
    this._setAppLockEnabled,
    GetPrivacyModeEnabledUseCase? getPrivacyModeEnabled,
    this._setPrivacyModeEnabled,
    this._canAuthenticate,
    this._authenticateUser,
    bool? initialEnabled,
    bool? initialLocked,
    bool? initialPrivacyMode,
  }) : super(
         _buildInitialState(
           getAppLockEnabled: getAppLockEnabled,
           getPrivacyModeEnabled: getPrivacyModeEnabled,
           initialEnabled: initialEnabled,
           initialLocked: initialLocked,
           initialPrivacyMode: initialPrivacyMode,
         ),
       ) {
    on<SecurityStarted>(_onStarted);
    on<SecurityAppPaused>(_onAppPaused);
    on<SecurityAppResumed>(_onAppResumed);
    on<SecurityUnlockRequested>(_onUnlockRequested);
    on<SecurityLockToggled>(_onLockToggled);
    on<SecurityPrivacyModeToggled>(_onPrivacyModeToggled);
    on<SecurityFeedbackCleared>(_onFeedbackCleared);
  }

  final SetAppLockEnabledUseCase? _setAppLockEnabled;
  final SetPrivacyModeEnabledUseCase? _setPrivacyModeEnabled;
  final CanAuthenticateUseCase? _canAuthenticate;
  final AuthenticateUserUseCase? _authenticateUser;

  static SecurityState _buildInitialState({
    GetAppLockEnabledUseCase? getAppLockEnabled,
    GetPrivacyModeEnabledUseCase? getPrivacyModeEnabled,
    bool? initialEnabled,
    bool? initialLocked,
    bool? initialPrivacyMode,
  }) {
    final bool enabled =
        initialEnabled ?? getAppLockEnabled?.call(const NoParams()) ?? false;
    final bool privacyEnabled =
        initialPrivacyMode ??
        getPrivacyModeEnabled?.call(const NoParams()) ??
        false;
    return SecurityState(
      isEnabled: enabled,
      isLocked: initialLocked ?? enabled,
      privacyModeEnabled: privacyEnabled,
    );
  }

  Future<void> _onStarted(
    SecurityStarted event,
    Emitter<SecurityState> emit,
  ) async {
    final bool supported =
        await _canAuthenticate?.call(const NoParams()) ?? true;
    emit(state.copyWith(isSupported: supported));

    if (state.isEnabled && state.isLocked && !state.isAuthenticating) {
      await _authenticateToUnlock(emit);
    }
  }

  void _onAppPaused(SecurityAppPaused event, Emitter<SecurityState> emit) {
    if (state.isEnabled && !state.isAuthenticating && !state.isLocked) {
      emit(state.copyWith(isLocked: true, clearFeedback: true));
    }
  }

  Future<void> _onAppResumed(
    SecurityAppResumed event,
    Emitter<SecurityState> emit,
  ) async {
    if (state.isEnabled && state.isLocked && !state.isAuthenticating) {
      await _authenticateToUnlock(emit);
    }
  }

  Future<void> _onUnlockRequested(
    SecurityUnlockRequested event,
    Emitter<SecurityState> emit,
  ) async {
    if (state.isAuthenticating) return;
    await _authenticateToUnlock(emit);
  }

  Future<void> _onLockToggled(
    SecurityLockToggled event,
    Emitter<SecurityState> emit,
  ) async {
    if (state.isAuthenticating) return;

    if (!state.isEnabled) {
      final bool supported =
          await _canAuthenticate?.call(const NoParams()) ?? false;
      if (!supported) {
        emit(
          state.copyWith(
            isSupported: false,
            feedbackMessage: 'قفل صفحه یا اثرانگشت روی این دستگاه فعال نیست',
            feedbackIsError: true,
            feedbackVersion: state.feedbackVersion + 1,
          ),
        );
        return;
      }

      emit(state.copyWith(isAuthenticating: true, clearFeedback: true));
      final bool authenticated =
          await _authenticateUser?.call(
            'برای فعال‌سازی قفل امنیتی سیاهه هویت خود را تأیید کنید',
          ) ??
          false;

      if (!authenticated) {
        emit(
          state.copyWith(
            isAuthenticating: false,
            feedbackMessage: 'فعال‌سازی قفل امنیتی انجام نشد',
            feedbackIsError: true,
            feedbackVersion: state.feedbackVersion + 1,
          ),
        );
        return;
      }

      await _setAppLockEnabled?.call(true);
      emit(
        state.copyWith(
          isEnabled: true,
          isLocked: false,
          isAuthenticating: false,
          isSupported: true,
          feedbackMessage: 'قفل امنیتی فعال شد',
          feedbackIsError: false,
          feedbackVersion: state.feedbackVersion + 1,
        ),
      );
      return;
    }

    emit(state.copyWith(isAuthenticating: true, clearFeedback: true));
    final bool authenticated =
        await _authenticateUser?.call(
          'برای غیرفعال‌سازی قفل امنیتی سیاهه هویت خود را تأیید کنید',
        ) ??
        false;

    if (!authenticated) {
      emit(
        state.copyWith(
          isAuthenticating: false,
          feedbackMessage: 'تأیید هویت برای غیرفعال‌سازی قفل انجام نشد',
          feedbackIsError: true,
          feedbackVersion: state.feedbackVersion + 1,
        ),
      );
      return;
    }

    await _setAppLockEnabled?.call(false);
    emit(
      state.copyWith(
        isEnabled: false,
        isLocked: false,
        isAuthenticating: false,
        feedbackMessage: 'قفل امنیتی غیرفعال شد',
        feedbackIsError: false,
        feedbackVersion: state.feedbackVersion + 1,
      ),
    );
  }

  Future<void> _onPrivacyModeToggled(
    SecurityPrivacyModeToggled event,
    Emitter<SecurityState> emit,
  ) async {
    final bool next = !state.privacyModeEnabled;
    await _setPrivacyModeEnabled?.call(next);
    emit(state.copyWith(privacyModeEnabled: next));
  }

  void _onFeedbackCleared(
    SecurityFeedbackCleared event,
    Emitter<SecurityState> emit,
  ) {
    emit(state.copyWith(clearFeedback: true));
  }

  Future<void> _authenticateToUnlock(Emitter<SecurityState> emit) async {
    emit(state.copyWith(isAuthenticating: true, clearFeedback: true));
    final bool authenticated =
        await _authenticateUser?.call(
          'برای ورود به سیاهه هویت خود را تأیید کنید',
        ) ??
        false;

    if (authenticated) {
      emit(
        state.copyWith(
          isLocked: false,
          isAuthenticating: false,
          clearFeedback: true,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isLocked: true,
          isAuthenticating: false,
          feedbackMessage: 'تأیید هویت انجام نشد. دوباره تلاش کنید.',
          feedbackIsError: true,
          feedbackVersion: state.feedbackVersion + 1,
        ),
      );
    }
  }
}
