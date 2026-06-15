import '../../../../features/dashboard/domain/entities/offer.dart';

class OfferModel {
  final String id;
  final String storeId;
  final String imageUrl;
  final String description;
  final String shopName;
  final bool isRedeemed;

  const OfferModel({
    required this.id,
    this.storeId = '',
    this.imageUrl = 'assets/images/offer.jpg',
    required this.description,
    this.shopName = '',
    this.isRedeemed = false,
  });

  factory OfferModel.fromShopJson(
    Map<String, dynamic> json, {
    required String shopId,
  }) {
    return OfferModel(
      id: json['offerId'] as String? ?? '',
      storeId: shopId,
      imageUrl: json['coverImageUrl'] as String? ?? '',
      description: json['offerDescription'] as String? ?? '',
    );
  }

  factory OfferModel.fromCategoryItemJson(Map<String, dynamic> json) {
    return OfferModel(
      id: json['offerId'] as String? ?? '',
      imageUrl: json['coverImageUrl'] as String? ?? '',
      description: json['offerDescription'] as String? ?? '',
      shopName: json['shopName'] as String? ?? '',
    );
  }

  Offer toEntity() => Offer(
    id: id,
    storeId: storeId,
    imageUrl: imageUrl,
    description: description,
    shopName: shopName,
    isRedeemed: isRedeemed,
  );
}

class CategoryOffersModel {
  final String categoryName;
  final List<OfferModel> offers;

  const CategoryOffersModel({required this.categoryName, required this.offers});

  factory CategoryOffersModel.fromJson(Map<String, dynamic> json) {
    return CategoryOffersModel(
      categoryName: json['categoryName'] as String? ?? '',
      offers: (json['offers'] as List? ?? [])
          .map(
            (e) => OfferModel.fromCategoryItemJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  CategoryOffers toEntity() => CategoryOffers(
    categoryName: categoryName,
    offers: offers.map((o) => o.toEntity()).toList(),
  );
}
