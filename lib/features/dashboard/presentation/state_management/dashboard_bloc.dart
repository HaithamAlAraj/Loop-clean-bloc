import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loop_clean/core/common/cubit/app_user_cubit.dart';
import 'package:loop_clean/core/common/cubit/offers_cubit.dart';
import 'package:loop_clean/core/common/cubit/stamps_cubit.dart';
import 'package:loop_clean/core/common/cubit/stores_cubit.dart';
import 'package:loop_clean/core/common/data/models/stamp_model.dart';
import 'package:loop_clean/core/common/domain/entities/user.dart';
import 'package:loop_clean/core/services/navigation_service.dart';
import 'package:loop_clean/core/common/data/models/category_model.dart';
import 'package:loop_clean/core/common/data/models/offer_model.dart';
import 'package:loop_clean/core/common/data/models/store_model.dart';
import 'package:loop_clean/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:loop_clean/features/dashboard/domain/usecases/get_categories.dart';
import 'package:loop_clean/features/dashboard/domain/usecases/get_category_offers.dart';
import 'package:loop_clean/features/dashboard/domain/usecases/get_completed_stamps.dart';
import 'package:loop_clean/features/dashboard/domain/usecases/get_shop_stamps_and_offers.dart';
import 'package:loop_clean/features/dashboard/domain/usecases/get_shops.dart';
import 'package:loop_clean/features/dashboard/domain/usecases/get_user_stamp_cards.dart';
import 'package:loop_clean/features/dashboard/presentation/pages/redeem_qr_screen.dart';
part 'dashboard_event.dart';
part 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardRepository _repository;
  final NavigationService _navigationService;
  final GetShopsUseCase _getShopsUseCase;
  final GetCategoriesUseCase _getCategoriesUseCase;
  final GetCategoryOffersUseCase _getCategoryOffersUseCase;
  final GetCompletedStampsUseCase _getCompletedStampsUseCase;
  final GetShopStampsAndOffersUseCase _getShopStampsAndOffersUseCase;
  final GetUserStampCardsUseCase _getUserStampCardsUseCase;
  final StoresCubit _storesCubit;
  final OffersCubit _offersCubit;
  final StampsCubit _stampsCubit;
  final AppUserCubit _appUserCubit;

  DashboardBloc({
    required DashboardRepository repository,
    required NavigationService navigationService,
    required GetShopsUseCase getShopsUseCase,
    required GetCategoriesUseCase getCategoriesUseCase,
    required GetCategoryOffersUseCase getCategoryOffersUseCase,
    required GetCompletedStampsUseCase getCompletedStampsUseCase,
    required GetShopStampsAndOffersUseCase getShopStampsAndOffersUseCase,
    required GetUserStampCardsUseCase getUserStampCardsUseCase,
    required StoresCubit storesCubit,
    required OffersCubit offersCubit,
    required StampsCubit stampsCubit,
    required AppUserCubit appUserCubit,
  }) : _repository = repository,
       _navigationService = navigationService,
       _getShopsUseCase = getShopsUseCase,
       _getCategoriesUseCase = getCategoriesUseCase,
       _getCategoryOffersUseCase = getCategoryOffersUseCase,
       _getCompletedStampsUseCase = getCompletedStampsUseCase,
       _getShopStampsAndOffersUseCase = getShopStampsAndOffersUseCase,
       _getUserStampCardsUseCase = getUserStampCardsUseCase,
       _storesCubit = storesCubit,
       _offersCubit = offersCubit,
       _stampsCubit = stampsCubit,
       _appUserCubit = appUserCubit,
        super(DashboardInitial()) {
    on<InitializeDashboard>(_onInitialize);
    on<FetchShops>(_onFetchShops);
    on<LoadMoreShops>(_onLoadMoreShops);
    on<FetchCategories>(_onFetchCategories);
    on<FetchCategoryOffers>(_onFetchCategoryOffers);
    on<FetchCompletedStamps>(_onFetchCompletedStamps);
    on<FetchShopDetail>(_onFetchShopDetail);
    on<SetTab>(_onSetTab);
    on<ToggleCategory>(_onToggleCategory);
    on<AddPoints>(_onAddPoints);
    on<RedeemOffer>(_onRedeemOffer);
    on<RedeemStamp>(_onRedeemStamp);
    on<RedeemPoints>(_onRedeemPoints);
    on<RefreshUserStamps>(_onRefreshUserStamps);
    on<UpdateUser>(_onUpdateUser);
  }

  Future<void> _onInitialize(
    InitializeDashboard event,
    Emitter<DashboardState> emit,
  ) async {
    final future = Future.wait([
      _fetchShopsInternal(null, null, emit),
      _fetchCategoryOffersInternal(emit),
      _fetchCategoriesInternal(emit),
      _fetchCompletedStampsInternal(emit),
      _fetchUserStampCardsInternal(emit),
    ]);
    emit(
      DashboardSuccess(
        user: event.user,
        initFuture: future,
        isFetchingShops: true,
      ),
    );
    await future;
    final s = state is DashboardSuccess ? state as DashboardSuccess : null;
    emit(
      DashboardSuccess(
        user: event.user,
        stores: s?.stores ?? const [],
        categories: s?.categories ?? const [],
        categoryOffers: s?.categoryOffers ?? const [],
        completedStamps: s?.completedStamps ?? const [],
        currentIndex: s?.currentIndex ?? 0,
        selectedCategories: s?.selectedCategories ?? const [],
        hasMore: s?.hasMore ?? true,
        initialized: true,
        isFetchingShops: false,
      ),
    );
  }

  Future<void> _onFetchShops(
    FetchShops event,
    Emitter<DashboardState> emit,
  ) async {
    await _fetchShopsInternal(
      event.categoryId,
      event.searchTerm,
      emit,
      loadMore: event.loadMore,
    );
  }

  Future<void> _fetchShopsInternal(
    String? categoryId,
    String? searchTerm,
    Emitter<DashboardState> emit, {
    bool loadMore = false,
  }) async {
    var s = state is DashboardSuccess ? state as DashboardSuccess : null;
    if (loadMore) {
      if (s?.isLoadingMore == true || s?.hasMore == false) return;
    }

    final pageNumber = loadMore ? (s?.currentPage ?? 1) : 1;
    final newStores = await _getShopsUseCase.call(
      categoryId: categoryId,
      searchTerm: searchTerm,
      pageNumber: pageNumber,
      pageSize: DashboardSuccess.pageSize,
    );

    s = state is DashboardSuccess ? state as DashboardSuccess : null;
    final updatedStores = loadMore && s != null
        ? [...s.stores, ...newStores]
        : newStores;
    final hasMore = newStores.length >= DashboardSuccess.pageSize;

    _storesCubit.setStores(updatedStores);

    emit(
      DashboardSuccess(
        user: s?.user,
        stores: updatedStores,
        categories: s?.categories ?? const [],
        categoryOffers: s?.categoryOffers ?? const [],
        completedStamps: s?.completedStamps ?? const [],
        initialized: s?.initialized ?? false,
        currentIndex: s?.currentIndex ?? 0,
        selectedCategories: s?.selectedCategories ?? const [],
        hasMore: hasMore,
        isLoadingMore: false,
        isFetchingShops: s?.isFetchingShops ?? false,
        initFuture: s?.initFuture,
        currentPage: loadMore ? (s?.currentPage ?? 1) + 1 : 2,
      ),
    );
  }

  Future<void> _onLoadMoreShops(
    LoadMoreShops event,
    Emitter<DashboardState> emit,
  ) async {
    final s = state is DashboardSuccess ? state as DashboardSuccess : null;
    final catId = s?.selectedCategories.isNotEmpty == true
        ? s!.selectedCategories.first.id
        : null;
    await _fetchShopsInternal(catId, null, emit, loadMore: true);
  }

  Future<void> _onFetchCategories(
    FetchCategories event,
    Emitter<DashboardState> emit,
  ) async {
    await _fetchCategoriesInternal(emit);
  }

  Future<void> _fetchCategoriesInternal(Emitter<DashboardState> emit) async {
    final categories = await _getCategoriesUseCase.call();
    final s = state is DashboardSuccess ? state as DashboardSuccess : null;
    emit(
      DashboardSuccess(
        user: s?.user,
        stores: s?.stores ?? const [],
        categories: categories,
        categoryOffers: s?.categoryOffers ?? const [],
        completedStamps: s?.completedStamps ?? const [],
        initialized: s?.initialized ?? false,
        currentIndex: s?.currentIndex ?? 0,
        selectedCategories: s?.selectedCategories ?? const [],
        hasMore: s?.hasMore ?? true,
        isLoadingMore: false,
        isFetchingShops: s?.isFetchingShops ?? false,
        initFuture: s?.initFuture,
        currentPage: s?.currentPage ?? 1,
      ),
    );
  }

  Future<void> _onFetchCategoryOffers(
    FetchCategoryOffers event,
    Emitter<DashboardState> emit,
  ) async {
    await _fetchCategoryOffersInternal(emit);
  }

  Future<void> _fetchCategoryOffersInternal(
    Emitter<DashboardState> emit,
  ) async {
    final offers = await _getCategoryOffersUseCase.call();
    _offersCubit.setCategoryOffers(offers);
    final s = state is DashboardSuccess ? state as DashboardSuccess : null;
    emit(
      DashboardSuccess(
        user: s?.user,
        stores: s?.stores ?? const [],
        categories: s?.categories ?? const [],
        categoryOffers: offers,
        completedStamps: s?.completedStamps ?? const [],
        initialized: s?.initialized ?? false,
        currentIndex: s?.currentIndex ?? 0,
        selectedCategories: s?.selectedCategories ?? const [],
        hasMore: s?.hasMore ?? true,
        isLoadingMore: false,
        isFetchingShops: s?.isFetchingShops ?? false,
        initFuture: s?.initFuture,
        currentPage: s?.currentPage ?? 1,
      ),
    );
  }

  Future<void> _onFetchCompletedStamps(
    FetchCompletedStamps event,
    Emitter<DashboardState> emit,
  ) async {
    await _fetchCompletedStampsInternal(emit);
  }

  Future<void> _fetchCompletedStampsInternal(
    Emitter<DashboardState> emit,
  ) async {
    final stamps = await _getCompletedStampsUseCase.call();
    final s = state is DashboardSuccess ? state as DashboardSuccess : null;
    emit(
      DashboardSuccess(
        user: s?.user,
        stores: s?.stores ?? const [],
        categories: s?.categories ?? const [],
        categoryOffers: s?.categoryOffers ?? const [],
        completedStamps: stamps,
        initialized: s?.initialized ?? false,
        currentIndex: s?.currentIndex ?? 0,
        selectedCategories: s?.selectedCategories ?? const [],
        hasMore: s?.hasMore ?? true,
        isLoadingMore: false,
        isFetchingShops: s?.isFetchingShops ?? false,
        initFuture: s?.initFuture,
        currentPage: s?.currentPage ?? 1,
      ),
    );
  }

  Future<void> _fetchUserStampCardsInternal(
    Emitter<DashboardState> emit,
  ) async {
    try {
      final stamps = await _getUserStampCardsUseCase.call();
      _stampsCubit.setStamps(stamps);
    } catch (_) {
      _stampsCubit.setStamps(const []);
    }
  }

  Future<void> _onFetchShopDetail(
    FetchShopDetail event,
    Emitter<DashboardState> emit,
  ) async {
    final s = state is DashboardSuccess ? state as DashboardSuccess : null;
    if (s == null) return;
    try {
      final (store, stamps, offers) = await _getShopStampsAndOffersUseCase.call(
        event.shopId,
      );
      final updated = store.copyWith(stamps: stamps, offers: offers);
      _storesCubit.updateStore(updated);
      final index = s.stores.indexWhere((s) => s.id == event.shopId);
      if (index != -1) {
        final newStores = [...s.stores];
        newStores[index] = updated;
        emit(
          DashboardSuccess(
            user: s.user,
            stores: newStores,
            categories: s.categories,
            categoryOffers: s.categoryOffers,
            completedStamps: s.completedStamps,
            initialized: s.initialized,
            currentIndex: s.currentIndex,
            selectedCategories: s.selectedCategories,
            hasMore: s.hasMore,
            isLoadingMore: false,
            isFetchingShops: s.isFetchingShops,
            initFuture: s.initFuture,
            currentPage: s.currentPage,
          ),
        );
      }
      event.completer.complete(updated);
    } catch (e) {
      event.completer.complete(s.storeById(event.shopId));
    }
  }

  void _onSetTab(SetTab event, Emitter<DashboardState> emit) {
    final s = state is DashboardSuccess ? state as DashboardSuccess : null;
    if (event.index == currentStateIndex(s)) return;
    emit(
      DashboardSuccess(
        user: s?.user,
        stores: s?.stores ?? const [],
        categories: s?.categories ?? const [],
        categoryOffers: s?.categoryOffers ?? const [],
        completedStamps: s?.completedStamps ?? const [],
        initialized: s?.initialized ?? false,
        currentIndex: event.index,
        selectedCategories: s?.selectedCategories ?? const [],
        hasMore: s?.hasMore ?? true,
        isLoadingMore: false,
        isFetchingShops: s?.isFetchingShops ?? false,
        initFuture: s?.initFuture,
        currentPage: s?.currentPage ?? 1,
      ),
    );
    if (event.index == 3) {
      add(FetchShops());
    }
  }

  int currentStateIndex(DashboardSuccess? s) => s?.currentIndex ?? 0;

  Future<void> _onToggleCategory(
    ToggleCategory event,
    Emitter<DashboardState> emit,
  ) async {
    final s = state is DashboardSuccess ? state as DashboardSuccess : null;
    final newSelected = [...(s?.selectedCategories ?? <CategoryModel>[])];
    if (newSelected.contains(event.category)) {
      newSelected.remove(event.category);
    } else {
      newSelected.add(event.category);
    }
    emit(
      DashboardSuccess(
        user: s?.user,
        stores: s?.stores ?? const [],
        categories: s?.categories ?? const [],
        categoryOffers: s?.categoryOffers ?? const [],
        completedStamps: s?.completedStamps ?? const [],
        initialized: s?.initialized ?? false,
        currentIndex: s?.currentIndex ?? 0,
        selectedCategories: newSelected,
        hasMore: s?.hasMore ?? true,
        isLoadingMore: false,
        isFetchingShops: s?.isFetchingShops ?? false,
        initFuture: s?.initFuture,
        currentPage: s?.currentPage ?? 1,
      ),
    );
    final catId = newSelected.isNotEmpty ? newSelected.first.id : null;
    await _fetchShopsInternal(catId, null, emit);
  }

  Future<void> _onAddPoints(
    AddPoints event,
    Emitter<DashboardState> emit,
  ) async {
    final s = state is DashboardSuccess ? state as DashboardSuccess : null;
    try {
      await _repository.addPoints(event.amount);
      if (s?.user != null) {
        final updatedUser = s!.user!.copyWith(
          points: s.user!.points + event.amount,
        );
        _appUserCubit.setUser(updatedUser);
        emit(
          DashboardSuccess(
            user: updatedUser,
            stores: s.stores,
            categories: s.categories,
            categoryOffers: s.categoryOffers,
            completedStamps: s.completedStamps,
            initialized: s.initialized,
            currentIndex: s.currentIndex,
            selectedCategories: s.selectedCategories,
            hasMore: s.hasMore,
            isLoadingMore: false,
            isFetchingShops: s.isFetchingShops,
            initFuture: s.initFuture,
            currentPage: s.currentPage,
          ),
        );
      }
    } catch (e) {
      _navigationService.snackbar(
        'Error',
        'Failed to save points. Please try again.',
      );
    }
  }

  Future<void> _onRedeemOffer(
    RedeemOffer event,
    Emitter<DashboardState> emit,
  ) async {
    final response = await _repository.generateOfferRedemptionQr(event.offerId);
    if (!response["success"]) {
      _navigationService.snackbar("Error", "Failed to generate redemption QR");
      return;
    }
    final data = response["data"] as Map<String, dynamic>;
    final qrId = data['qrId'] as String;
    final expiresAt = data['expiresAtUtc'] != null
        ? DateTime.tryParse(data['expiresAtUtc'] as String)
        : null;
    await _navigationService.to(
      RedeemQrScreen(
        payload: qrId,
        title: 'Redeem ${event.offerTitle}',
        expiresAt: expiresAt,
      ),
    );
    await Future.wait([
      _fetchCompletedStampsInternal(emit),
      _fetchCategoryOffersInternal(emit),
    ]);
  }

  Future<void> _onRedeemStamp(
    RedeemStamp event,
    Emitter<DashboardState> emit,
  ) async {
    if (event.stamp.id.isEmpty) {
      _navigationService.snackbar(
        "Error",
        "Cannot redeem: stamp ID is missing",
      );
      return;
    }
    final response = await _repository.generateStampRedemptionQr(
      event.stamp.id,
    );
    if (!response["success"]) {
      _navigationService.snackbar("Error", "Failed to generate redemption QR");
      return;
    }
    final data = response["data"] as Map<String, dynamic>;
    final qrId = data['qrId'] as String;
    final expiresAt = data['expiresAtUtc'] != null
        ? DateTime.tryParse(data['expiresAtUtc'] as String)
        : null;
    await _navigationService.to(
      RedeemQrScreen(
        payload: qrId,
        title: 'Redeem ${event.stamp.itemName}',
        expiresAt: expiresAt,
      ),
    );
    await Future.wait([
      _fetchCompletedStampsInternal(emit),
      _fetchCategoryOffersInternal(emit),
    ]);
  }

  Future<void> _onRedeemPoints(
    RedeemPoints event,
    Emitter<DashboardState> emit,
  ) async {
    if (event.requestedPoints <= 0) {
      _navigationService.snackbar(
        "",
        'Enter a valid number of points to redeem.',
      );
      return;
    }
    if (event.requestedPoints > event.balance) {
      _navigationService.snackbar(
        "",
        'You only have ${event.balance.toStringAsFixed(0)} points available.',
      );
      return;
    }
    final response = await _repository.generatePointsRedemptionQr(
      event.requestedPoints,
    );
    if (!response["success"]) {
      _navigationService.snackbar("Error", "Failed to generate QR");
      return;
    }
    final data = response["data"] as Map<String, dynamic>;
    final qrId = data['qrId'] as String;
    final expiresAt = data['expiresAtUtc'] != null
        ? DateTime.tryParse(data['expiresAtUtc'] as String)
        : null;
    await _navigationService.to(
      RedeemQrScreen(
        payload: qrId,
        title: 'Redeem ${event.requestedPoints} points',
        expiresAt: expiresAt,
      ),
    );
    await Future.wait([
      _fetchCompletedStampsInternal(emit),
      _fetchCategoryOffersInternal(emit),
    ]);
  }

  Future<void> _onRefreshUserStamps(
    RefreshUserStamps event,
    Emitter<DashboardState> emit,
  ) async {
    await _fetchCompletedStampsInternal(emit);
  }

  void _onUpdateUser(UpdateUser event, Emitter<DashboardState> emit) {
    final s = state is DashboardSuccess ? state as DashboardSuccess : null;
    if (s == null) return;
    emit(
      DashboardSuccess(
        user: event.user,
        stores: s.stores,
        categories: s.categories,
        categoryOffers: s.categoryOffers,
        completedStamps: s.completedStamps,
        initialized: s.initialized,
        currentIndex: s.currentIndex,
        selectedCategories: s.selectedCategories,
        hasMore: s.hasMore,
        isLoadingMore: false,
        isFetchingShops: s.isFetchingShops,
        initFuture: s.initFuture,
        currentPage: s.currentPage,
      ),
    );
  }
}
