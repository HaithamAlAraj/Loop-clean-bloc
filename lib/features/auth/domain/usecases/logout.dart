import '../../../../core/services/auth_storage.dart';
import '../repositories/auth_repository.dart';

class LogoutUseCase {
  final AuthRepository _repository;

  LogoutUseCase(this._repository);

  Future<void> call() async {
    try {
      await _repository.logout();
    } catch (_) {}
    await AuthStorage.clearAccessToken();
    await AuthStorage.clearRefreshToken();
  }
}
