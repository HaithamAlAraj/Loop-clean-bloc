import '../../../../core/common/data/models/store_model.dart';
import '../repositories/dashboard_repository.dart';

class GetShopsUseCase {
  final DashboardRepository _repository;

  GetShopsUseCase(this._repository);

  Future<List<StoreModel>> call({
    String? categoryId,
    String? searchTerm,
    int pageNumber = 1,
    int pageSize = 10,
  }) => _repository.getShops(
    categoryId: categoryId,
    searchTerm: searchTerm,
    pageNumber: pageNumber,
    pageSize: pageSize,
  );
}
