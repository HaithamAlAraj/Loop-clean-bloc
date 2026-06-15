import '../../../../core/network/api_service.dart';
import 'package:http/http.dart' as http;

class ScanRemoteSource {
  final ApiService _apiService;

  ScanRemoteSource({ApiService? apiService})
    : _apiService = apiService ?? ApiService(client: http.Client());

  Future<Map<String, dynamic>> processReceiptOcr(
    String mallId,
    String fileName,
    List<int> fileBytes,
  ) => _apiService.processReceiptOcr(mallId, fileName, fileBytes);

  Future<Map<String, dynamic>> scanCollectQr(String qrId) =>
      _apiService.scanCollectQr(qrId);

  Future<Map<String, dynamic>> confirmRedemptionQr(String qrId) =>
      _apiService.confirmRedemptionQr(qrId);

  Future<Map<String, dynamic>> confirmOfferRedemption(String qrId) =>
      _apiService.confirmOfferRedemption(qrId);

  void dispose() => _apiService.dispose();
}
