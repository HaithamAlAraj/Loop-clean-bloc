import '../../../../core/network/api_service.dart';
import 'package:http/http.dart' as http;

class ProfileRemoteSource {
  final ApiService _apiService;

  ProfileRemoteSource({ApiService? apiService})
    : _apiService = apiService ?? ApiService(client: http.Client());

  Future<Map<String, dynamic>> updateMyProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? gender,
    String? profileImageUrl,
  }) => _apiService.updateMyProfile(
    firstName: firstName,
    lastName: lastName,
    phone: phone,
    gender: gender,
    profileImageUrl: profileImageUrl,
  );

  Future<Map<String, dynamic>> getLoginUserDetails() =>
      _apiService.getLoginUserDetails();

  void dispose() => _apiService.dispose();
}
