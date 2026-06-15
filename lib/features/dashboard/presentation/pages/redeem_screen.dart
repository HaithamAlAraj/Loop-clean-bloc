import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';
import '../../../../core/common/cubit/app_user_cubit.dart';
import '../../../../core/common/cubit/stores_cubit.dart';
import '../../../../core/common/domain/entities/user.dart';
import '../../../../core/themes/color_palette.dart';
import '../state_management/dashboard_bloc.dart';
import '../widgets/redeem_widgets/redeem_points_card.dart';
import '../widgets/redeem_widgets/redeem_stamp_card.dart';

class RedeemScreen extends StatefulWidget {
  const RedeemScreen({super.key});

  @override
  State<RedeemScreen> createState() => _RedeemScreenState();
}

class _RedeemScreenState extends State<RedeemScreen> {
  final pointsController = TextEditingController();

  @override
  void dispose() {
    pointsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select<AppUserCubit, User?>((c) => c.currentUser);
    final blocState = context.watch<DashboardBloc>().state;
    final storesState = context.watch<StoresCubit>().state;
    final pointsBalance = user?.points ?? 0;
    final cashValue = user?.evaluatedValue ?? 0;
    final minRedemptionThreshold = user?.minRedemptionThreshold ?? 0;
    final stamps = blocState.completedStamps;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorPalette.primary,
        toolbarHeight: 1.h,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 1.h),
            Text(
              'Completed Stamps',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 1.h),
            if (stamps.isEmpty)
              Text(
                'No completed stamps yet.',
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.65),
                  fontWeight: FontWeight.w500,
                ),
              )
            else
              Column(
                children: stamps.map((stamp) {
                  final storeName =
                      stamp.shopName ??
                      (storesState is StoresLoaded
                          ? context.read<StoresCubit>().storeName(stamp.storeId)
                          : 'Store');
                  return Padding(
                    padding: EdgeInsets.only(bottom: 1.h),
                    child: RedeemStampCard(
                      stamp: stamp,
                      storeName: storeName,
                      onRedeem: () => context.read<DashboardBloc>().add(
                        RedeemStamp(stamp, storeName),
                      ),
                    ),
                  );
                }).toList(),
              ),
            SizedBox(height: 2.h),
            Text(
              'Redeem Points',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 1.h),
            RedeemPointsCard(
              pointsBalance: pointsBalance,
              cashValue: cashValue,
              minRedemptionThreshold: minRedemptionThreshold,
              controller: pointsController,
              onRedeem: () {
                final int? requestedPoints = int.tryParse(
                  pointsController.text.trim(),
                );
                if (requestedPoints == null || requestedPoints <= 0) {
                  return;
                }
                context.read<DashboardBloc>().add(
                  RedeemPoints(pointsBalance, requestedPoints),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
