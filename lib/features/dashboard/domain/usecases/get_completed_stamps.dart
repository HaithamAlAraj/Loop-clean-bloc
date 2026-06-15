import '../../../../core/common/data/models/stamp_model.dart';
import '../repositories/dashboard_repository.dart';

class GetCompletedStampsUseCase {
  final DashboardRepository _repository;

  GetCompletedStampsUseCase(this._repository);

  Future<List<StampModel>> call() => _repository.getCompletedStamps();
}

