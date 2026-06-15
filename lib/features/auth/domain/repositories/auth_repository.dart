import '../../../../core/common/domain/entities/user.dart';

abstract interface class AuthRepository {
  Future<User> login(String email, String password);
  Future<void> register(
    String email,
    String firstName,
    String lastName,
    String phone,
    String gender,
    String password,
  );
  Future<void> forgotPassword(String email);
  Future<void> refreshToken(String refreshToken);
  Future<void> logout();
  Future<User> getLoginUserDetails();
}
