import 'package:siaheh/domain/repositories/onboarding_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class GetOnboardingCompletedUseCase implements SyncUseCase<bool, NoParams> {
  const GetOnboardingCompletedUseCase(this._repository);

  final OnboardingRepository _repository;

  @override
  bool call(NoParams params) => _repository.isOnboardingCompleted();
}
