import 'package:siaheh/domain/repositories/onboarding_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class SetOnboardingCompletedUseCase implements PlainUseCase<void, bool> {
  const SetOnboardingCompletedUseCase(this._repository);

  final OnboardingRepository _repository;

  @override
  Future<void> call(bool params) => _repository.setOnboardingCompleted(params);
}
