import '../../../../core/common/data/models/stamp_model.dart';
import '../../../../core/network/api_url.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../../../../core/common/data/models/offer_model.dart';
import '../../../../core/common/data/models/category_model.dart';
import '../../../../core/common/data/models/store_model.dart';
import '../sources/dashboard_remote_source.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteSource _remoteSource;

  DashboardRepositoryImpl({DashboardRemoteSource? remoteSource})
    : _remoteSource = remoteSource ?? DashboardRemoteSource();

  @override
  Future<List<StoreModel>> getShops({
    String? categoryId,
    String? searchTerm,
    int pageNumber = 1,
    int pageSize = 10,
  }) async {
    final response = await _remoteSource.getShops(
      ApiUrl.defaultMallId,
      categoryId,
      searchTerm,
      pageNumber: pageNumber,
      pageSize: pageSize,
    );
    if (response["success"] && response["data"] is Map) {
      final paginatedData = response["data"] as Map<String, dynamic>;
      final shopList = paginatedData["data"];
      if (shopList is List) {
        return shopList
            .map((e) => StoreModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    }
    return [];
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final response = await _remoteSource.getCategories(ApiUrl.defaultMallId);
    if (response["success"] && response["data"] is List) {
      return (response["data"] as List)
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  @override
  Future<List<CategoryOffersModel>> getCategoryOffers() async {
    try {
      final response = await _remoteSource.getOffersByShopCategory(
        ApiUrl.defaultMallId,
      );
      if (response["success"] && response["data"] is List) {
        return (response["data"] as List)
            .map((e) => CategoryOffersModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<List<StampModel>> getUserStampCards() async {
    final response = await _remoteSource.getUserStampCards();
    if (response["success"] && response["data"] is List) {
      return (response["data"] as List).map((e) {
        final json = e as Map<String, dynamic>;
        final completed = json['stampsCounter'] as int? ?? 0;
        final required = json['stampsRequired'] as int? ?? 0;
        return StampModel(
          id: json['stampId'] as String? ?? '',
          storeId: json['storeId'] as String?,
          itemName: json['stampName'] as String? ?? '',
          description: json['stampDescription'] as String?,
          totalSlots: required,
          completedSlots: completed,
          icon: StampModel.iconFromString(json['iconUrl'] as String?),
          isCompleted: json['isComplete'] as bool? ?? false,
          shopName: json['shopName'] as String?,
        );
      }).toList();
    }
    return [];
  }

  @override
  Future<List<StampModel>> getCompletedStamps() async {
    final response = await _remoteSource.getCompletedStamps();
    if (response["success"] && response["data"] is List) {
      return (response["data"] as List).map((e) {
        final json = e as Map<String, dynamic>;
        final description = json['stampDescription'] as String? ?? '';
        return StampModel(
          id: json['stampId'] as String? ?? '',
          itemName: description,
          description: description,
          totalSlots: 1,
          completedSlots: 1,
          icon: StampModel.iconFromString(json['iconUrl'] as String?),
          isCompleted: true,
          shopName: json['shopName'] as String?,
        );
      }).toList();
    }
    return [];
  }

  @override
  Future<StoreModel> getShopById(String shopId) async {
    final response = await _remoteSource.getShopById(
      ApiUrl.defaultMallId,
      shopId,
    );
    if (!response["success"]) throw Exception('Failed to fetch shop');
    return StoreModel.fromDetailJson(
      response["data"] as Map<String, dynamic>,
      shopId: shopId,
    );
  }

  @override
  Future<(StoreModel, List<StampModel>, List<OfferModel>)>
  getShopStampsAndOffers(String shopId) async {
    final detailFuture = _remoteSource.getShopById(
      ApiUrl.defaultMallId,
      shopId,
    );
    final stampsFuture = _remoteSource.getStamps(ApiUrl.defaultMallId, shopId);
    final offersFuture = _remoteSource.getOffersByShop(
      ApiUrl.defaultMallId,
      shopId,
    );

    final results = await Future.wait([
      detailFuture,
      stampsFuture,
      offersFuture,
    ]);

    final detailData = results[0];
    final stampsData = results[1];
    final offersData = results[2];

    StoreModel store;
    if (detailData["success"]) {
      store = StoreModel.fromDetailJson(
        detailData["data"] as Map<String, dynamic>,
        shopId: shopId,
      );
    } else {
      throw Exception('Failed to fetch store details');
    }

    List<StampModel> stamps = [];
    if (stampsData["success"] && stampsData["data"] is List) {
      stamps = (stampsData["data"] as List).map((e) {
        final json = e as Map<String, dynamic>;
        final completed = json['stampsCounter'] as int? ?? 0;
        final required = json['stampsRequired'] as int? ?? 0;
        return StampModel(
          id: '',
          itemName: json['stampName'] as String? ?? '',
          description: json['stampDescription'] as String?,
          totalSlots: required,
          completedSlots: completed,
          icon: StampModel.iconFromString(json['iconUrl'] as String?),
          isCompleted: json['isComplete'] as bool? ?? false,
        );
      }).toList();
    }

    List<OfferModel> offers = [];
    if (offersData["success"] && offersData["data"] is List) {
      offers = (offersData["data"] as List)
          .map(
            (e) => OfferModel.fromShopJson(
              e as Map<String, dynamic>,
              shopId: shopId,
            ),
          )
          .where((o) => !o.isRedeemed)
          .toList();
    }

    return (store, stamps, offers);
  }

  @override
  Future<Map<String, dynamic>> generateOfferRedemptionQr(String offerId) async {
    return _remoteSource.generateOfferRedemptionQr(offerId);
  }

  @override
  Future<Map<String, dynamic>> generateStampRedemptionQr(String stampId) async {
    return _remoteSource.generateRedemptionQr(stampId);
  }

  @override
  Future<Map<String, dynamic>> generatePointsRedemptionQr(int points) async {
    return _remoteSource.generatePointsRedemptionQr(points);
  }

  @override
  Future<void> addPoints(int amount) async {
    final response = await _remoteSource.addPoints(amount);
    if (!response["success"]) throw Exception('Failed to add points');
  }

  void dispose() => _remoteSource.dispose();
}
