/// Contract for persisting and reading the local app-lock toggle.
abstract interface class SecurityLocalDataSource {
  bool get isAppLockEnabled;

  Future<void> setAppLockEnabled(bool enabled);
}
