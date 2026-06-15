import '../../../../core/network/api_service.dart';
import 'package:http/http.dart' as http;

class AuthRemoteSource {
  final ApiService _apiService;

  AuthRemoteSource({ApiService? apiService})
    : _apiService = apiService ?? ApiService(client: http.Client());

  Future<Map<String, dynamic>> login(String email, String password) =>
      _apiService.login(email, password);

  Future<Map<String, dynamic>> register(
    String email,
    String firstName,
    String lastName,
    String phone,
    String gender,
    String password,
  ) =>
      _apiService.register(email, firstName, lastName, phone, gender, password);

  Future<Map<String, dynamic>> forgotPassword(String email) =>
      _apiService.forgotPassword(email);

  Future<Map<String, dynamic>> refreshToken(String refreshToken) =>
      _apiService.refreshToken(refreshToken);

  Future<Map<String, dynamic>> logout() => _apiService.logout();

  Future<Map<String, dynamic>> getLoginUserDetails() =>
      _apiService.getLoginUserDetails();

  Future<Map<String, dynamic>> getUserPointsBalance(String mallId) =>
      _apiService.getUserPointsBalance(mallId);

  Future<Map<String, dynamic>> getUserStampCards() =>
      _apiService.getUserStampCards();

  void dispose() => _apiService.dispose();
}
