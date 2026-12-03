import 'package:siaheh/data/datasources/biometric_data_source.dart';
import 'package:siaheh/data/datasources/security_local_data_source.dart';
import 'package:siaheh/domain/repositories/security_repository.dart';

/// Single source of truth for app-lock preference and local authentication.
class SecurityRepositoryImpl implements SecurityRepository {
  SecurityRepositoryImpl(this._localDataSource, this._biometricDataSource);

  final SecurityLocalDataSource _localDataSource;
  final BiometricDataSource _biometricDataSource;

  @override
  bool isAppLockEnabled() => _localDataSource.isAppLockEnabled;

  @override
  Future<void> setAppLockEnabled(bool enabled) =>
      _localDataSource.setAppLockEnabled(enabled);

  @override
  bool isPrivacyModeEnabled() => _localDataSource.isPrivacyModeEnabled;

  @override
  Future<void> setPrivacyModeEnabled(bool enabled) =>
      _localDataSource.setPrivacyModeEnabled(enabled);

  @override
  Future<bool> canAuthenticate() => _biometricDataSource.canAuthenticate();

  @override
  Future<bool> authenticate({required String localizedReason}) =>
      _biometricDataSource.authenticate(localizedReason: localizedReason);
}
