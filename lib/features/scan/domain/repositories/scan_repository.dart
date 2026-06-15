abstract interface class ScanRepository {
  Future<Map<String, dynamic>> processReceiptOcr(
    String mallId,
    String fileName,
    List<int> fileBytes,
  );
  Future<Map<String, dynamic>> scanCollectQr(String qrId);
  Future<Map<String, dynamic>> confirmRedemptionQr(String qrId);
  Future<Map<String, dynamic>> confirmOfferRedemption(String qrId);
}
