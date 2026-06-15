import '../../../../core/common/domain/entities/user.dart';
import '../../../../core/network/api_url.dart';
import '../../../../core/services/auth_storage.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';
import '../sources/auth_remote_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteSource _remoteSource;

  AuthRepositoryImpl({AuthRemoteSource? remoteSource})
    : _remoteSource = remoteSource ?? AuthRemoteSource();

  @override
  Future<User> login(String email, String password) async {
    final response = await _remoteSource.login(email, password);
    if (!response["success"]) {
      final error = response["error"];
      final message = error is Map
          ? (error["error"] ?? 'Login failed')
          : 'Login failed';
      throw Exception(message.toString());
    }
    final data = response["data"] as Map<String, dynamic>;

    final accessToken = (data['token'] ?? data['accessToken']) as String?;
    final refreshToken = data['refreshToken'] as String?;
    if (accessToken != null) {
      await AuthStorage.setAccessToken(accessToken);
    }
    if (refreshToken != null) {
      await AuthStorage.setRefreshToken(refreshToken);
    }

    final pointsResp = await _remoteSource.getUserPointsBalance(
      ApiUrl.defaultMallId,
    );
    double points = 0;
    double evaluatedValue = 0;
    int minRedemptionThreshold = 0;
    if (pointsResp["success"] && pointsResp["data"] is Map) {
      final pd = pointsResp["data"] as Map<String, dynamic>;
      points = (pd['totalPoints'] as num?)?.toDouble() ?? 0;
      evaluatedValue = (pd['evaluatedValue'] as num?)?.toDouble() ?? 0;
      minRedemptionThreshold =
          (pd['minRedemptionThreshold'] as num?)?.toInt() ?? 0;
    }

    final userModel = UserModel(
      id: data['id'] as String? ?? '',
      firstName: data['firstName'] as String? ?? '',
      lastName: data['lastName'] as String? ?? '',
      phoneNumber: data['phone'] as String? ?? '',
      email: data['email'] as String? ?? '',
      gender: data['gender'] as String? ?? '',
      profileImageUrl: data['profileImageUrl'] as String? ?? '',
      points: points,
      evaluatedValue: evaluatedValue,
      minRedemptionThreshold: minRedemptionThreshold,
    );
    return userModel.toEntity();
  }

  @override
  Future<void> register(
    String email,
    String firstName,
    String lastName,
    String phone,
    String gender,
    String password,
  ) async {
    final response = await _remoteSource.register(
      email,
      firstName,
      lastName,
      phone,
      gender,
      password,
    );
    if (!response["success"]) {
      final error = response["error"];
      final message = error is Map
          ? (error["error"] ?? 'Registration failed')
          : 'Registration failed';
      throw Exception(message.toString());
    }
  }

  @override
  Future<void> forgotPassword(String email) async {
    final response = await _remoteSource.forgotPassword(email);
    if (!response["success"]) {
      throw Exception('Failed to send reset email');
    }
  }

  @override
  Future<void> refreshToken(String refreshToken) async {
    final response = await _remoteSource.refreshToken(refreshToken);
    if (!response["success"]) {
      throw Exception('Failed to refresh token');
    }
  }

  @override
  Future<void> logout() async {
    await _remoteSource.logout();
  }

  @override
  Future<User> getLoginUserDetails() async {
    final response = await _remoteSource.getLoginUserDetails();
    if (!response["success"]) {
      throw Exception('Failed to fetch user details');
    }
    return _userFromResponse(response);
  }

  Future<User> _userFromResponse(Map<String, dynamic> response) async {
    final data = response["data"] as Map<String, dynamic>;
    final pointsResp = await _remoteSource.getUserPointsBalance(
      ApiUrl.defaultMallId,
    );
    double points = 0;
    double evaluatedValue = 0;
    int minRedemptionThreshold = 0;
    if (pointsResp["success"] && pointsResp["data"] is Map) {
      final pd = pointsResp["data"] as Map<String, dynamic>;
      points = (pd['totalPoints'] as num?)?.toDouble() ?? 0;
      evaluatedValue = (pd['evaluatedValue'] as num?)?.toDouble() ?? 0;
      minRedemptionThreshold =
          (pd['minRedemptionThreshold'] as num?)?.toInt() ?? 0;
    }
    final userModel = UserModel(
      id: data['id'] as String? ?? '',
      email: data['email'] as String? ?? '',
      firstName: data['firstName'] as String? ?? '',
      lastName: data['lastName'] as String? ?? '',
      phoneNumber: data['phone'] as String? ?? '',
      gender: data['gender'] as String? ?? '',
      profileImageUrl: data['profileImageUrl'] as String? ?? '',
      points: points,
      evaluatedValue: evaluatedValue,
      minRedemptionThreshold: minRedemptionThreshold,
    );
    return userModel.toEntity();
  }

  void dispose() => _remoteSource.dispose();
}
