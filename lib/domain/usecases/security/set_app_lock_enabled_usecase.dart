import 'package:siaheh/domain/repositories/security_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class SetAppLockEnabledUseCase implements PlainUseCase<void, bool> {
  const SetAppLockEnabledUseCase(this._repository);

  final SecurityRepository _repository;

  @override
  Future<void> call(bool params) => _repository.setAppLockEnabled(params);
}
