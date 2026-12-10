abstract interface class OnboardingLocalDataSource {
  bool get onboardingCompleted;
  Future<void> setOnboardingCompleted(bool completed);
}
