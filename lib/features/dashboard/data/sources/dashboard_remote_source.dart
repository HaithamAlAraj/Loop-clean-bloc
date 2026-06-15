import 'package:http/http.dart' as http;
import '../../../../core/network/api_service.dart';

class DashboardRemoteSource {
  final ApiService _apiService;

  DashboardRemoteSource({ApiService? apiService})
    : _apiService = apiService ?? ApiService(client: http.Client());

  Future<Map<String, dynamic>> getShops(
    String mallId,
    String? categoryId,
    String? searchTerm, {
    int pageNumber = 1,
    int pageSize = 10,
  }) => _apiService.getShops(
    mallId,
    categoryId,
    searchTerm,
    pageNumber: pageNumber,
    pageSize: pageSize,
  );

  Future<Map<String, dynamic>> getShopById(String mallId, String shopId) =>
      _apiService.getShopById(mallId, shopId);

  Future<Map<String, dynamic>> getCategories(String mallId) =>
      _apiService.getCategories(mallId);

  Future<Map<String, dynamic>> getOffersByShopCategory(String mallId) =>
      _apiService.getOffersByShopCategory(mallId);

  Future<Map<String, dynamic>> getOffersByShop(String mallId, String shopId) =>
      _apiService.getOffersByShop(mallId, shopId);

  Future<Map<String, dynamic>> getStamps(String mallId, String shopId) =>
      _apiService.getStamps(mallId, shopId);

  Future<Map<String, dynamic>> getCompletedStamps() =>
      _apiService.getCompletedStamps();

  Future<Map<String, dynamic>> getUserStampCards() =>
      _apiService.getUserStampCards();

  Future<Map<String, dynamic>> generateOfferRedemptionQr(String offerId) =>
      _apiService.generateOfferRedemptionQr(offerId);

  Future<Map<String, dynamic>> generateRedemptionQr(String stampId) =>
      _apiService.generateRedemptionQr(stampId);

  Future<Map<String, dynamic>> generatePointsRedemptionQr(int points) =>
      _apiService.generatePointsRedemptionQr(points);

  Future<Map<String, dynamic>> addPoints(int amount) =>
      _apiService.addPoints(amount);

  void dispose() => _apiService.dispose();
}
