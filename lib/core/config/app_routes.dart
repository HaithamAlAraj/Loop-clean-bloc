import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../features/dashboard/presentation/pages/offer_detail_screen.dart';
import '../../features/dashboard/presentation/pages/store_profile_screen.dart';
import '../../features/dashboard/presentation/pages/dashboard_screen.dart';
import '../../features/auth/presentation/pages/login_screen.dart';
import '../../features/auth/presentation/pages/signup_screen.dart';

class AppRoutes {
  static const String dashboard = '/dashboard';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String storeProfile = '/store-profile';
  static const String offerDetail = '/offer-detail';

  static List<GetPage> get pages => [
        GetPage(
          name: dashboard,
          page: () => const DashboardScreen(),
        ),
        GetPage(
          name: login,
          page: () => const LoginScreen(),
        ),
        GetPage(
          name: signup,
          page: () => const SignupScreen(),
        ),
        GetPage(
          name: storeProfile,
          page: () {
            final args = Get.arguments as Map<String, dynamic>;
            return StoreProfileScreen(
              store: args['store'],
              onRedeemOffer: args['onRedeemOffer'] as void Function(
                String, String,
              )?,
            );
          },
        ),
        GetPage(
          name: offerDetail,
          page: () {
            final args = Get.arguments as Map<String, dynamic>;
            return OfferDetailScreen(
              imageUrl: args['imageUrl'] as String,
              storeName: args['storeName'] as String,
              description: args['description'] as String,
              store: args['store'],
              offerId: (args['offerId'] as String?) ?? '',
              onRedeem: args['onRedeem'] as VoidCallback?,
            );
          },
        ),
      ];
}
