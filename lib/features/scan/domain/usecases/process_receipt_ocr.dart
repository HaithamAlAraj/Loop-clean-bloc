import '../repositories/scan_repository.dart';

class ProcessReceiptOcrUseCase {
  final ScanRepository _repository;

  ProcessReceiptOcrUseCase(this._repository);

  Future<Map<String, dynamic>> call(
    String mallId,
    String fileName,
    List<int> fileBytes,
  ) => _repository.processReceiptOcr(mallId, fileName, fileBytes);
}
