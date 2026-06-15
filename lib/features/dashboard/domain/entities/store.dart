import '../../../../core/common/domain/entities/stamp.dart';
import 'offer.dart';

class Store {
  final String id;
  final String coverImageLink;
  final String logoLink;
  final String name;
  final Map<String, String> socialMediaLinks;
  final String? categoryName;
  final List<Stamp> stamps;
  final List<Offer> offers;

  const Store({
    required this.id,
    this.coverImageLink = 'assets/images/cover1.jpg',
    this.logoLink = 'assets/images/store_logo.jpg',
    required this.name,
    this.socialMediaLinks = const {},
    this.categoryName,
    this.stamps = const [],
    this.offers = const [],
  });
}

