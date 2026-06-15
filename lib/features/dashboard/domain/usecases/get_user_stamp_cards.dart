import '../../../../core/common/data/models/stamp_model.dart';
import '../repositories/dashboard_repository.dart';

class GetUserStampCardsUseCase {
  final DashboardRepository _repository;

  GetUserStampCardsUseCase(this._repository);

  Future<List<StampModel>> call() => _repository.getUserStampCards();
}
