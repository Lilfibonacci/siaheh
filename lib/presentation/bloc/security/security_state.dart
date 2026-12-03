import 'package:equatable/equatable.dart';

class SecurityState extends Equatable {
  const SecurityState({
    this.isEnabled = false,
    this.isLocked = false,
    this.isAuthenticating = false,
    this.isSupported = true,
    this.privacyModeEnabled = false,
    this.feedbackMessage,
    this.feedbackIsError = false,
    this.feedbackVersion = 0,
  });

  final bool isEnabled;
  final bool isLocked;
  final bool isAuthenticating;
  final bool isSupported;
  final bool privacyModeEnabled;
  final String? feedbackMessage;
  final bool feedbackIsError;
  final int feedbackVersion;

  SecurityState copyWith({
    bool? isEnabled,
    bool? isLocked,
    bool? isAuthenticating,
    bool? isSupported,
    bool? privacyModeEnabled,
    String? feedbackMessage,
    bool? feedbackIsError,
    int? feedbackVersion,
    bool clearFeedback = false,
  }) => SecurityState(
    isEnabled: isEnabled ?? this.isEnabled,
    isLocked: isLocked ?? this.isLocked,
    isAuthenticating: isAuthenticating ?? this.isAuthenticating,
    isSupported: isSupported ?? this.isSupported,
    privacyModeEnabled: privacyModeEnabled ?? this.privacyModeEnabled,
    feedbackMessage: clearFeedback
        ? null
        : (feedbackMessage ?? this.feedbackMessage),
    feedbackIsError: clearFeedback
        ? false
        : (feedbackIsError ?? this.feedbackIsError),
    feedbackVersion: feedbackVersion ?? this.feedbackVersion,
  );

  @override
  List<Object?> get props => [
    isEnabled,
    isLocked,
    isAuthenticating,
    isSupported,
    privacyModeEnabled,
    feedbackMessage,
    feedbackIsError,
    feedbackVersion,
  ];
}
