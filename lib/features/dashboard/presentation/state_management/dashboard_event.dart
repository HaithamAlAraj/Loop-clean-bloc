part of 'dashboard_bloc.dart';

sealed class DashboardEvent {}

final class InitializeDashboard extends DashboardEvent {
  final User user;
  InitializeDashboard(this.user);
}

final class FetchShops extends DashboardEvent {
  final String? categoryId;
  final String? searchTerm;
  final bool loadMore;
  FetchShops({this.categoryId, this.searchTerm, this.loadMore = false});
}

final class LoadMoreShops extends DashboardEvent {}

final class FetchCategories extends DashboardEvent {}

final class FetchCategoryOffers extends DashboardEvent {}

final class FetchCompletedStamps extends DashboardEvent {}

final class FetchShopDetail extends DashboardEvent {
  final String shopId;
  final Completer<StoreModel?> completer;
  FetchShopDetail(this.shopId, this.completer);
}

final class SetTab extends DashboardEvent {
  final int index;
  SetTab(this.index);
}

final class ToggleCategory extends DashboardEvent {
  final CategoryModel category;
  ToggleCategory(this.category);
}

final class AddPoints extends DashboardEvent {
  final int amount;
  AddPoints(this.amount);
}

final class RedeemOffer extends DashboardEvent {
  final String offerId;
  final String offerTitle;
  RedeemOffer(this.offerId, this.offerTitle);
}

final class RedeemStamp extends DashboardEvent {
  final StampModel stamp;
  final String storeName;
  RedeemStamp(this.stamp, this.storeName);
}

final class RedeemPoints extends DashboardEvent {
  final double balance;
  final int requestedPoints;
  RedeemPoints(this.balance, this.requestedPoints);
}

final class RefreshUserStamps extends DashboardEvent {}

final class UpdateUser extends DashboardEvent {
  final User user;
  UpdateUser(this.user);
}
