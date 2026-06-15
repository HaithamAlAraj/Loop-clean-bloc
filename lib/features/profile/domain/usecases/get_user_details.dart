import '../entities/profile_user.dart';
import '../repositories/profile_repository.dart';

class GetUserDetailsUseCase {
  final ProfileRepository _repository;

  GetUserDetailsUseCase(this._repository);

  Future<ProfileUser> call() => _repository.getLoginUserDetails();
}
