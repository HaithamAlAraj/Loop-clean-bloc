import '../entities/profile_user.dart';
import '../repositories/profile_repository.dart';

class UpdateProfileUseCase {
  final ProfileRepository _repository;

  UpdateProfileUseCase(this._repository);

  Future<ProfileUser> call({
    String? firstName,
    String? lastName,
    String? phone,
    String? gender,
    String? profileImageUrl,
  }) => _repository.updateProfile(
    firstName: firstName,
    lastName: lastName,
    phone: phone,
    gender: gender,
    profileImageUrl: profileImageUrl,
  );
}
