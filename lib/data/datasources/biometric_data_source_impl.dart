import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:siaheh/data/datasources/biometric_data_source.dart';

/// `local_auth`-backed implementation supporting fingerprint, Face ID, and
/// device PIN/pattern/passcode fallback (`biometricOnly: false`).
class BiometricDataSourceImpl implements BiometricDataSource {
  BiometricDataSourceImpl({LocalAuthentication? auth})
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> canAuthenticate() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final supported = await _auth.isDeviceSupported();
      return canCheck || supported;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> authenticate({required String localizedReason}) async {
    try {
      return await _auth.authenticate(
        localizedReason: localizedReason,
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException {
      return false;
    } on PlatformException {
      return false;
    } catch (_) {
      return false;
    }
  }
}
