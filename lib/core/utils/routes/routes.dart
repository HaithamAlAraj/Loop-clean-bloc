import 'package:get/get.dart';
import 'package:loop_clean/core/utils/routes/routes_string.dart';
import 'package:loop_clean/features/dashboard/presentation/pages/dashboard_screen.dart';
import 'package:loop_clean/features/dashboard/presentation/pages/home_screen.dart';
import 'package:loop_clean/features/auth/presentation/pages/login_screen.dart';
import 'package:loop_clean/features/auth/presentation/pages/signup_screen.dart';
import 'package:loop_clean/splash_screen.dart';

class Routes {
  final List<GetPage> getPages = [
    GetPage(name: RoutesString.splash, page: () => const SplashScreen()),
    GetPage(name: RoutesString.login, page: () => LoginScreen()),
    GetPage(name: RoutesString.signup, page: () => SignupScreen()),
    GetPage(name: RoutesString.dashboard, page: () => const DashboardScreen()),
    GetPage(name: RoutesString.home, page: () => HomeScreen()),
  ];
}
