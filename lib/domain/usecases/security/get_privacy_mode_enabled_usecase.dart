import 'package:siaheh/domain/repositories/security_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class GetPrivacyModeEnabledUseCase implements SyncUseCase<bool, NoParams> {
  const GetPrivacyModeEnabledUseCase(this._repository);

  final SecurityRepository _repository;

  @override
  bool call(NoParams params) => _repository.isPrivacyModeEnabled();
}
