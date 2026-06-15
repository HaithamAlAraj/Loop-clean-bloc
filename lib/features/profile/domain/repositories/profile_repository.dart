import '../entities/profile_user.dart';

abstract interface class ProfileRepository {
  Future<ProfileUser> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? gender,
    String? profileImageUrl,
  });
  Future<ProfileUser> getLoginUserDetails();
}
