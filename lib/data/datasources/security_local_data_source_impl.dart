import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:siaheh/data/datasources/security_local_data_source.dart';

/// Hive-backed implementation of [SecurityLocalDataSource] stored inside the
/// shared `sync_meta` box under `'local_auth_enabled'`.
class SecurityLocalDataSourceImpl implements SecurityLocalDataSource {
  SecurityLocalDataSourceImpl(this._metaBox);

  static const String metaBoxName = 'sync_meta';
  static const String _appLockKey = 'local_auth_enabled';
  static const String _privacyModeKey = 'privacy_mode_enabled';

  final Box<dynamic> _metaBox;

  static Future<SecurityLocalDataSourceImpl> open({
    Box<dynamic>? metaBox,
  }) async {
    final box = metaBox ?? await Hive.openBox<dynamic>(metaBoxName);
    return SecurityLocalDataSourceImpl(box);
  }

  @override
  bool get isAppLockEnabled => (_metaBox.get(_appLockKey) as bool?) ?? false;

  @override
  Future<void> setAppLockEnabled(bool enabled) =>
      _metaBox.put(_appLockKey, enabled);

  @override
  bool get isPrivacyModeEnabled =>
      (_metaBox.get(_privacyModeKey) as bool?) ?? false;

  @override
  Future<void> setPrivacyModeEnabled(bool enabled) =>
      _metaBox.put(_privacyModeKey, enabled);
}
