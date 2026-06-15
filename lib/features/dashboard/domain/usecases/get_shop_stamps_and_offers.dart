import '../../../../core/common/data/models/stamp_model.dart';
import '../../../../core/common/data/models/offer_model.dart';
import '../../../../core/common/data/models/store_model.dart';
import '../repositories/dashboard_repository.dart';

class GetShopStampsAndOffersUseCase {
  final DashboardRepository _repository;

  GetShopStampsAndOffersUseCase(this._repository);

  Future<(StoreModel, List<StampModel>, List<OfferModel>)> call(
    String shopId,
  ) => _repository.getShopStampsAndOffers(shopId);
}
