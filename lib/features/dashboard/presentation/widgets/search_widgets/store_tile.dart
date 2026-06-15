import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import '../../../../../core/themes/color_palette.dart';
import '../../../../../core/common/widgets/safe_network_image.dart';
import '../../../../../core/common/data/models/store_model.dart';
import '../../../../../core/config/app_routes.dart';
import '../../state_management/dashboard_bloc.dart';
import 'package:sizer/sizer.dart';

class StoreTile extends StatelessWidget {
  const StoreTile({super.key, required this.store});

  final StoreModel store;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 16.w,
          height: 16.w,
          color: ColorPalette.primary.withValues(alpha: 0.12),
          alignment: Alignment.center,
          child: SafeNetworkImage(
            imageUrl: store.logoLink,
            fit: BoxFit.contain,
          ),
        ),
      ),
      title: Text(
        store.name,
        style: TextStyle(fontWeight: FontWeight.w500, fontSize: 18.sp),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        store.formattedTags,
        style: TextStyle(fontSize: 15.sp),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right),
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
    );
  }
}
