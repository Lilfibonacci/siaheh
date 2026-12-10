abstract interface class OnboardingRepository {
  bool isOnboardingCompleted();
  Future<void> setOnboardingCompleted(bool completed);
}
