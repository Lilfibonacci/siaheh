import 'package:siaheh/domain/repositories/security_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class GetAppLockEnabledUseCase implements SyncUseCase<bool, NoParams> {
  const GetAppLockEnabledUseCase(this._repository);

  final SecurityRepository _repository;

  @override
  bool call(NoParams params) => _repository.isAppLockEnabled();
}
