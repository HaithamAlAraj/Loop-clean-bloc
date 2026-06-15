import '../../../../core/common/data/models/offer_model.dart';
import '../repositories/dashboard_repository.dart';

class GetCategoryOffersUseCase {
  final DashboardRepository _repository;

  GetCategoryOffersUseCase(this._repository);

  Future<List<CategoryOffersModel>> call() => _repository.getCategoryOffers();
}
