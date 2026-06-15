import 'core/common/cubit/app_user_cubit.dart';
import 'core/common/cubit/stores_cubit.dart';
import 'core/common/cubit/offers_cubit.dart';
import 'core/common/cubit/stamps_cubit.dart';
import 'core/di/service_locator.dart';
import 'core/services/navigation_service.dart';
import 'core/config/app_routes.dart';
import 'features/dashboard/presentation/state_management/dashboard_bloc.dart';
import 'features/profile/presentation/state_management/profile_bloc.dart';
import 'features/scan/presentation/state_management/scan_bloc.dart';
import 'features/auth/presentation/state_management/auth_bloc.dart';
import 'features/auth/domain/usecases/login.dart';
import 'features/auth/domain/usecases/register.dart';
import 'features/auth/domain/usecases/check_token.dart';
import 'features/auth/domain/usecases/logout.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/profile/domain/usecases/update_profile.dart';
import 'features/profile/domain/repositories/profile_repository.dart';
import 'features/scan/domain/usecases/process_receipt_ocr.dart';
import 'features/scan/domain/usecases/scan_qr.dart';
import 'features/scan/domain/repositories/scan_repository.dart';
import 'features/dashboard/domain/usecases/get_categories.dart';
import 'features/dashboard/domain/usecases/get_category_offers.dart';
import 'features/dashboard/domain/usecases/get_completed_stamps.dart';
import 'features/dashboard/domain/usecases/get_shop_stamps_and_offers.dart';
import 'features/dashboard/domain/usecases/get_shops.dart';
import 'features/dashboard/domain/usecases/get_user_stamp_cards.dart';
import 'features/dashboard/domain/repositories/dashboard_repository.dart';
import 'splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setupServiceLocator();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final StoresCubit storesCubit;
  late final OffersCubit offersCubit;
  late final StampsCubit stampsCubit;

  @override
  void initState() {
    super.initState();
    storesCubit = StoresCubit();
    offersCubit = OffersCubit();
    stampsCubit = StampsCubit();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AppUserCubit()),
        BlocProvider.value(value: storesCubit),
        BlocProvider.value(value: offersCubit),
        BlocProvider.value(value: stampsCubit),
        BlocProvider(
          create: (_) => AuthBloc(
            loginUseCase: LoginUseCase(sl<AuthRepository>()),
            registerUseCase: RegisterUseCase(sl<AuthRepository>()),
            checkTokenUseCase: CheckTokenUseCase(sl<AuthRepository>()),
            logoutUseCase: LogoutUseCase(sl<AuthRepository>()),
            navigationService: sl<NavigationService>(),
          ),
        ),
        BlocProvider(
          create: (_) => ProfileBloc(
            updateProfileUseCase: UpdateProfileUseCase(sl<ProfileRepository>()),
            navigationService: sl<NavigationService>(),
          ),
        ),
        BlocProvider(
          create: (context) {
            final repo = sl<DashboardRepository>();
            return DashboardBloc(
              repository: repo,
              navigationService: sl<NavigationService>(),
              getShopsUseCase: GetShopsUseCase(repo),
              getCategoriesUseCase: GetCategoriesUseCase(repo),
              getCategoryOffersUseCase: GetCategoryOffersUseCase(repo),
              getCompletedStampsUseCase: GetCompletedStampsUseCase(repo),
              getShopStampsAndOffersUseCase: GetShopStampsAndOffersUseCase(
                repo,
              ),
              getUserStampCardsUseCase: GetUserStampCardsUseCase(repo),
              storesCubit: storesCubit,
              offersCubit: offersCubit,
              stampsCubit: stampsCubit,
              appUserCubit: context.read<AppUserCubit>(),
            );
          },
        ),
        BlocProvider(
          create: (context) => ScanBloc(
            processReceiptOcrUseCase: ProcessReceiptOcrUseCase(
              sl<ScanRepository>(),
            ),
            scanQrUseCase: ScanQrUseCase(sl<ScanRepository>()),
            navigationService: sl<NavigationService>(),
            appUserCubit: context.read<AppUserCubit>(),
          ),
        ),
      ],
      child: Sizer(
        builder: (context, orientation, screenType) => GetMaterialApp(
          debugShowCheckedModeBanner: false,
          home: const SplashScreen(),
          getPages: AppRoutes.pages,
          theme: ThemeData(scaffoldBackgroundColor: Colors.white),
        ),
      ),
    );
  }
}
