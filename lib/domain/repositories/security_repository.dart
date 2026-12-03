/// Contract for persisting app-lock settings and running local biometric /
/// device credential authentication.
abstract interface class SecurityRepository {
  bool isAppLockEnabled();

  Future<void> setAppLockEnabled(bool enabled);

  bool isPrivacyModeEnabled();

  Future<void> setPrivacyModeEnabled(bool enabled);

  Future<bool> canAuthenticate();

  Future<bool> authenticate({required String localizedReason});
}
