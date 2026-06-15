part of 'dashboard_bloc.dart';

sealed class DashboardState {
  const DashboardState();
  int get currentIndex => 0;
  bool get initialized => false;
  bool get isLoadingMore => false;
  bool get hasMore => false;
  User? get user => null;
  List<StoreModel> get stores => [];
  List<CategoryModel> get categories => [];
  List<CategoryOffersModel> get categoryOffers => [];
  List<StampModel> get completedStamps => [];
  List<CategoryModel> get selectedCategories => [];
  double get pointsBalance => user?.points ?? 0;
  double get cashValue => user?.evaluatedValue ?? 0;
  int get minRedemptionThreshold => user?.minRedemptionThreshold ?? 0;
  StoreModel? storeByName(String name) => null;
  StoreModel? storeById(String storeId) => null;
  String storeName(String? storeId) => 'Store';
  List<StoreModel> getFilteredStores(String query) => [];
}

final class DashboardInitial extends DashboardState {}

final class DashboardLoading extends DashboardState {}

final class DashboardSuccess extends DashboardState {
  @override
  final User? user;
  @override
  final List<StoreModel> stores;
  @override
  final List<CategoryModel> categories;
  @override
  final List<CategoryOffersModel> categoryOffers;
  @override
  final List<StampModel> completedStamps;
  @override
  final bool initialized;
  @override
  final int currentIndex;
  @override
  final List<CategoryModel> selectedCategories;
  @override
  final bool hasMore;
  @override
  final bool isLoadingMore;
  final bool isFetchingShops;
  final Future<void>? initFuture;
  final int currentPage;

  static const int pageSize = 10;

  const DashboardSuccess({
    this.user,
    this.stores = const [],
    this.categories = const [],
    this.categoryOffers = const [],
    this.completedStamps = const [],
    this.initialized = false,
    this.currentIndex = 0,
    this.selectedCategories = const [],
    this.hasMore = true,
    this.isLoadingMore = false,
    this.isFetchingShops = false,
    this.initFuture,
    this.currentPage = 1,
  });

  Future<void> get initialization => initFuture ?? Future.value();

  @override
  double get pointsBalance => user?.points ?? 0;
  @override
  double get cashValue => user?.evaluatedValue ?? 0;
  @override
  int get minRedemptionThreshold => user?.minRedemptionThreshold ?? 0;

  @override
  StoreModel? storeByName(String name) {
    try {
      return stores.firstWhere(
        (s) => s.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  StoreModel? storeById(String storeId) {
    try {
      return stores.firstWhere((s) => s.id == storeId);
    } catch (_) {
      return null;
    }
  }

  @override
  String storeName(String? storeId) {
    if (storeId == null) return 'Store';
    try {
      return stores.firstWhere((s) => s.id == storeId).name;
    } catch (_) {
      return 'Store';
    }
  }

  @override
  List<StoreModel> getFilteredStores(String query) {
    final lowerQuery = query.trim().toLowerCase();
    return stores.where((store) {
      final matchesQuery = lowerQuery.isEmpty ||
          store.name.toLowerCase().contains(lowerQuery) ||
          (store.categoryName?.toLowerCase().contains(lowerQuery) ?? false);
      final matchesCategory = selectedCategories.isEmpty ||
          selectedCategories.every(
            (cat) => store.categoryName?.toLowerCase() == cat.name.toLowerCase(),
          );
      return matchesQuery && matchesCategory;
    }).toList();
  }
}

final class DashboardFailure extends DashboardState {
  final String message;
  DashboardFailure(this.message);
}
