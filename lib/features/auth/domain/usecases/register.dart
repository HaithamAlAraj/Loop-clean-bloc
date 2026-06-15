import '../repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository _repository;

  RegisterUseCase(this._repository);

  Future<void> call({
    required String email,
    required String firstName,
    required String lastName,
    required String phone,
    required String gender,
    required String password,
  }) =>
      _repository.register(email, firstName, lastName, phone, gender, password);
}
