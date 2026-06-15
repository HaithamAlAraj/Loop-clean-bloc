import '../../../../core/services/auth_storage.dart';
import '../../../../core/common/domain/entities/user.dart';
import '../repositories/auth_repository.dart';

class CheckTokenUseCase {
  final AuthRepository _repository;

  CheckTokenUseCase(this._repository);

  Future<User?> call() async {
    final token = await AuthStorage.getAccessToken();
    if (token == null) return null;
    try {
      return await _repository.getLoginUserDetails();
    } catch (_) {
      await AuthStorage.clearAccessToken();
      await AuthStorage.clearRefreshToken();
      return null;
    }
  }
}

