import 'package:siaheh/data/datasources/onboarding_local_data_source.dart';
import 'package:siaheh/domain/repositories/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  const OnboardingRepositoryImpl(this._localDataSource);

  final OnboardingLocalDataSource _localDataSource;

  @override
  bool isOnboardingCompleted() => _localDataSource.onboardingCompleted;

  @override
  Future<void> setOnboardingCompleted(bool completed) =>
      _localDataSource.setOnboardingCompleted(completed);
}
