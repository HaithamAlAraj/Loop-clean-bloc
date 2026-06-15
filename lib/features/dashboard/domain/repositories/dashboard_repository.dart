import '../../../../core/common/data/models/stamp_model.dart';
import '../../../../core/common/data/models/store_model.dart';
import '../../../../core/common/data/models/category_model.dart';
import '../../../../core/common/data/models/offer_model.dart';

abstract interface class DashboardRepository {
  Future<List<StoreModel>> getShops({
    String? categoryId,
    String? searchTerm,
    int pageNumber = 1,
    int pageSize = 10,
  });
  Future<List<CategoryModel>> getCategories();
  Future<List<CategoryOffersModel>> getCategoryOffers();
  Future<List<StampModel>> getCompletedStamps();
  Future<List<StampModel>> getUserStampCards();
  Future<StoreModel> getShopById(String shopId);
  Future<(StoreModel, List<StampModel>, List<OfferModel>)>
  getShopStampsAndOffers(String shopId);
  Future<Map<String, dynamic>> generateOfferRedemptionQr(String offerId);
  Future<Map<String, dynamic>> generateStampRedemptionQr(String stampId);
  Future<Map<String, dynamic>> generatePointsRedemptionQr(int points);
  Future<void> addPoints(int amount);
}
