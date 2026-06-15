import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import 'package:flutter/material.dart';
import '../../../../core/common/cubit/offers_cubit.dart';
import '../../../../core/common/cubit/stamps_cubit.dart';
import '../../../../core/common/cubit/stores_cubit.dart';
import '../../../../core/common/data/models/stamp_model.dart';
import '../../../../core/common/widgets/stamp_card.dart';
import '../../../../core/themes/color_palette.dart';
import '../../../../core/common/data/models/offer_model.dart';
import '../../../../core/common/data/models/store_model.dart';
import '../../../../core/config/app_routes.dart';
import 'wheel_screen.dart';
import '../state_management/dashboard_bloc.dart';
import '../../../../core/common/widgets/offer_card.dart';
import '../widgets/shop_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _shopScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _shopScrollController.addListener(_onShopScroll);
  }

  void _onShopScroll() {
    final state = context.read<DashboardBloc>().state;
    if (_shopScrollController.position.pixels >=
        _shopScrollController.position.maxScrollExtent - 200) {
      if (!state.isLoadingMore && state.hasMore) {
        context.read<DashboardBloc>().add(LoadMoreShops());
      }
    }
  }

  @override
  void dispose() {
    _shopScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final storesState = context.watch<StoresCubit>().state;
    final offersState = context.watch<OffersCubit>().state;
    final stampsState = context.watch<StampsCubit>().state;
    final blocState = context.watch<DashboardBloc>().state;

    final stores = storesState is StoresLoaded
        ? storesState.stores
        : <StoreModel>[];
    final categoryOffers = offersState is OffersLoaded
        ? offersState.categoryOffers
        : <CategoryOffersModel>[];
    final stamps = stampsState is StampsLoaded
        ? stampsState.stamps
        : <StampModel>[];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorPalette.primary,
        toolbarHeight: 1.h,
        automaticallyImplyLeading: false,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => const WheelScreen()),
        backgroundColor: ColorPalette.primary,
        child: Image.asset(
          "assets/images/wheel.png",
          width: 10.w,
          height: 10.w,
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 3.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (stamps.isNotEmpty) ...[
                SizedBox(height: 1.h),
                Text(
                  "Stamps",
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 20.sp,
                  ),
                ),
                ClipRRect(
                  clipBehavior: Clip.none,
                  child: SizedBox(
                    height: 23.h,
                    child: ListView.separated(
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.w,
                        vertical: 1.h,
                      ),
                      scrollDirection: Axis.horizontal,
                      itemCount: stamps.length,
                      itemBuilder: (context, index) {
                        return StampCard(stamp: stamps[index]);
                      },
                      separatorBuilder: (context, _) => SizedBox(width: 4.w),
                    ),
                  ),
                ),
                SizedBox(height: 2.h),
              ],
              SizedBox(height: 1.h),
              Text(
                "Shops",
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20.sp),
              ),
              SizedBox(
                height: 20.h,
                child: ClipRRect(
                  clipBehavior: Clip.none,
                  child: ListView.separated(
                    controller: _shopScrollController,
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 1.h,
                    ),
                    itemCount: stores.length + (blocState.hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == stores.length) {
                        return Padding(
                          padding: EdgeInsets.symmetric(horizontal: 2.w),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      return ShopCard(store: stores[index]);
                    },
                    separatorBuilder: (context, _) => SizedBox(width: 3.w),
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                "Offers",
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20.sp),
              ),
              ...categoryOffers
                  .where((c) => c.offers.isNotEmpty)
                  .map(
                    (category) => Padding(
                      padding: EdgeInsets.only(left: 3.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 1.h),
                          Text(
                            category.categoryName,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 18.sp,
                            ),
                          ),
                          SizedBox(
                            height: 32.h,
                            child: ClipRRect(
                              clipBehavior: Clip.none,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: category.offers.length,
                                itemBuilder: (context, index) {
                                  final deal = category.offers[index];
                                  return Container(
                                    margin: EdgeInsets.only(right: 4.w),
                                    child: Align(
                                      alignment: Alignment.topCenter,
                                      child: SizedBox(
                                        width: 80.w,
                                        child: OfferCard(
                                          offer: deal,
                                          storeName: deal.shopName,
                                          onTap: () {
                                            final store = context
                                                .read<StoresCubit>()
                                                .storeByName(deal.shopName);
                                            Get.toNamed(
                                              AppRoutes.offerDetail,
                                              arguments: {
                                                'imageUrl': deal.imageUrl,
                                                'storeName': deal.shopName,
                                                'description': deal.description,
                                                'store': store,
                                                'offerId': deal.id,
                                                'onRedeem': deal.id.isNotEmpty
                                                    ? () => context
                                                          .read<DashboardBloc>()
                                                          .add(
                                                            RedeemOffer(
                                                              deal.id,
                                                              deal.description,
                                                            ),
                                                          )
                                                    : null,
                                              },
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}
