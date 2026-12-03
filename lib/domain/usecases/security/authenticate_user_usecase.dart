import 'package:siaheh/domain/repositories/security_repository.dart';
import 'package:siaheh/domain/usecases/usecase.dart';

class AuthenticateUserUseCase implements PlainUseCase<bool, String> {
  const AuthenticateUserUseCase(this._repository);

  final SecurityRepository _repository;

  @override
  Future<bool> call(String params) =>
      _repository.authenticate(localizedReason: params);
}
