import '../../domain/repositories/scan_repository.dart';
import '../sources/scan_remote_source.dart';

class ScanRepositoryImpl implements ScanRepository {
  final ScanRemoteSource _remoteSource;

  ScanRepositoryImpl({ScanRemoteSource? remoteSource})
    : _remoteSource = remoteSource ?? ScanRemoteSource();

  @override
  Future<Map<String, dynamic>> processReceiptOcr(
    String mallId,
    String fileName,
    List<int> fileBytes,
  ) async {
    final response = await _remoteSource.processReceiptOcr(
      mallId,
      fileName,
      fileBytes,
    );
    if (response["success"]) return response;
    throw Exception('Failed to process receipt');
  }

  @override
  Future<Map<String, dynamic>> scanCollectQr(String qrId) async {
    final response = await _remoteSource.scanCollectQr(qrId);
    if (response["success"]) return response;
    throw Exception('Failed to scan QR');
  }

  @override
  Future<Map<String, dynamic>> confirmRedemptionQr(String qrId) async {
    final response = await _remoteSource.confirmRedemptionQr(qrId);
    if (response["success"]) return response;
    throw Exception('Failed to confirm redemption');
  }

  @override
  Future<Map<String, dynamic>> confirmOfferRedemption(String qrId) async {
    final response = await _remoteSource.confirmOfferRedemption(qrId);
    if (response["success"]) return response;
    throw Exception('Failed to confirm offer redemption');
  }

  void dispose() => _remoteSource.dispose();
}
