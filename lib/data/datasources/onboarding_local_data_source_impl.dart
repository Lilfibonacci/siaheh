import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:siaheh/data/datasources/onboarding_local_data_source.dart';

/// Hive-backed implementation of [OnboardingLocalDataSource].
///
/// Shares the `sync_meta` box used by theme and security preferences so no extra
/// Hive box open is needed at startup.
class OnboardingLocalDataSourceImpl implements OnboardingLocalDataSource {
  OnboardingLocalDataSourceImpl(this._metaBox);

  static const String _completedKey = 'onboarding_completed';

  final Box<dynamic> _metaBox;

  @override
  bool get onboardingCompleted => _metaBox.get(_completedKey) == true;

  @override
  Future<void> setOnboardingCompleted(bool completed) =>
      _metaBox.put(_completedKey, completed);
}
