import '../../domain/entities/profile_user.dart';
import '../../domain/repositories/profile_repository.dart';
import '../sources/profile_remote_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteSource _remoteSource;

  ProfileRepositoryImpl({ProfileRemoteSource? remoteSource})
    : _remoteSource = remoteSource ?? ProfileRemoteSource();

  @override
  Future<ProfileUser> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? gender,
    String? profileImageUrl,
  }) async {
    final response = await _remoteSource.updateMyProfile(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      gender: gender,
      profileImageUrl: profileImageUrl,
    );
    if (response["success"]) {
      final data = response["data"] as Map<String, dynamic>;
      return ProfileUser(
        id: data['id'] as String? ?? '',
        firstName: data['firstName'] as String? ?? '',
        lastName: data['lastName'] as String? ?? '',
        phoneNumber: data['phone'] as String? ?? '',
        email: data['email'] as String? ?? '',
        gender: data['gender'] as String? ?? '',
        profileImageUrl: data['profileImageUrl'] as String? ?? '',
      );
    }
    throw Exception('Failed to update profile');
  }

  @override
  Future<ProfileUser> getLoginUserDetails() async {
    final response = await _remoteSource.getLoginUserDetails();
    if (!response["success"]) throw Exception('Failed to fetch user');
    final data = response["data"] as Map<String, dynamic>;
    return ProfileUser(
      id: data['id'] as String? ?? '',
      firstName: data['firstName'] as String? ?? '',
      lastName: data['lastName'] as String? ?? '',
      phoneNumber: data['phone'] as String? ?? '',
      email: data['email'] as String? ?? '',
      gender: data['gender'] as String? ?? '',
      profileImageUrl: data['profileImageUrl'] as String? ?? '',
    );
  }

  void dispose() => _remoteSource.dispose();
}
