/// Contract for persisting and reading local security & privacy preferences.
abstract interface class SecurityLocalDataSource {
  bool get isAppLockEnabled;

  Future<void> setAppLockEnabled(bool enabled);

  bool get isPrivacyModeEnabled;

  Future<void> setPrivacyModeEnabled(bool enabled);
}
