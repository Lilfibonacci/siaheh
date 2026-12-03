/// Platform contract for checking and prompting biometric / device-PIN
/// local authentication.
abstract interface class BiometricDataSource {
  Future<bool> canAuthenticate();

  Future<bool> authenticate({required String localizedReason});
}
