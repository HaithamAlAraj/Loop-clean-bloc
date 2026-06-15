class Offer {
  final String id;
  final String storeId;
  final String imageUrl;
  final String description;
  final String shopName;
  final bool isRedeemed;

  const Offer({
    required this.id,
    this.storeId = '',
    this.imageUrl = 'assets/images/offer.jpg',
    required this.description,
    this.shopName = '',
    this.isRedeemed = false,
  });
}

class CategoryOffers {
  final String categoryName;
  final List<Offer> offers;

  const CategoryOffers({
    required this.categoryName,
    required this.offers,
  });
}
