import 'dart:async';
import '../../../../core/common/widgets/safe_network_image.dart';
import '../../../../core/common/data/models/store_model.dart';
import '../../../../core/config/app_routes.dart';
import '../state_management/dashboard_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

class ShopCard extends StatelessWidget {
  const ShopCard({super.key, required this.store});

  final StoreModel store;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final completer = Completer<StoreModel?>();
        context.read<DashboardBloc>().add(FetchShopDetail(store.id, completer));
        final updated = await completer.future;
        Get.toNamed(
          AppRoutes.storeProfile,
          arguments: {
            'store': updated ?? store,
            'onRedeemOffer': (String offerId, String description) => context
                .read<DashboardBloc>()
                .add(RedeemOffer(offerId, description)),
          },
        );
      },
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: Colors.grey.shade200,
        elevation: 2,
        child: Container(
          width: 28.w,
          padding: EdgeInsets.all(2.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 14.w,
                  height: 14.w,
                  color: Colors.grey.shade300,
                  alignment: Alignment.center,
                  child: SafeNetworkImage(
                    imageUrl: store.logoLink,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                store.name,
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16.sp),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
