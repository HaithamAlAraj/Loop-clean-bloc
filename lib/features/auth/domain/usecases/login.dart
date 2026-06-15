import '../../../../core/common/domain/entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _repository;

  LoginUseCase(this._repository);

  Future<User> call(String email, String password) async {
    final user = await _repository.login(email, password);
    return user;
  }
}
