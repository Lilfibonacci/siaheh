import 'package:siaheh/domain/repositories/security_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class SetPrivacyModeEnabledUseCase implements PlainUseCase<void, bool> {
  const SetPrivacyModeEnabledUseCase(this._repository);

  final SecurityRepository _repository;

  @override
  Future<void> call(bool params) => _repository.setPrivacyModeEnabled(params);
}
