import 'package:siaheh/domain/repositories/security_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class CanAuthenticateUseCase implements PlainUseCase<bool, NoParams> {
  const CanAuthenticateUseCase(this._repository);

  final SecurityRepository _repository;

  @override
  Future<bool> call(NoParams params) => _repository.canAuthenticate();
}
