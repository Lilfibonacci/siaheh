import 'package:equatable/equatable.dart';

/// All events handled by [SecurityBloc].
sealed class SecurityEvent extends Equatable {
  const SecurityEvent();

  @override
  List<Object?> get props => [];
}

/// Checks device authentication capability and unlocks if app lock is active.
final class SecurityStarted extends SecurityEvent {
  const SecurityStarted();
}

/// Locks the app immediately when backgrounded (unless a biometric dialog is
/// already open).
final class SecurityAppPaused extends SecurityEvent {
  const SecurityAppPaused();
}

/// Prompts authentication when returning to foreground while locked.
final class SecurityAppResumed extends SecurityEvent {
  const SecurityAppResumed();
}

/// User tapped "باز کردن قفل" on [AppLockOverlay].
final class SecurityUnlockRequested extends SecurityEvent {
  const SecurityUnlockRequested();
}

/// User tapped the lock toggle button in Settings / Security.
final class SecurityLockToggled extends SecurityEvent {
  const SecurityLockToggled();
}

/// Toggles global privacy mode (masking all displayed balances & amounts).
final class SecurityPrivacyModeToggled extends SecurityEvent {
  const SecurityPrivacyModeToggled();
}

/// Clears transient error/status feedback.
final class SecurityFeedbackCleared extends SecurityEvent {
  const SecurityFeedbackCleared();
}
