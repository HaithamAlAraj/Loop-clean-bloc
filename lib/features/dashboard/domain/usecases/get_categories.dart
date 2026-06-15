import '../../../../core/common/data/models/category_model.dart';
import '../repositories/dashboard_repository.dart';

class GetCategoriesUseCase {
  final DashboardRepository _repository;

  GetCategoriesUseCase(this._repository);

  Future<List<CategoryModel>> call() => _repository.getCategories();
}
