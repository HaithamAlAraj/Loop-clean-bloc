import '../repositories/scan_repository.dart';

class ScanQrUseCase {
  final ScanRepository _repository;

  ScanQrUseCase(this._repository);

  Future<Map<String, dynamic>> call(String qrId) =>
      _repository.scanCollectQr(qrId);
}
