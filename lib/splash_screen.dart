import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'core/common/cubit/app_user_cubit.dart';
import 'core/services/auth_storage.dart';
import 'core/config/app_routes.dart';
import 'features/auth/presentation/state_management/auth_bloc.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final authBloc = context.read<AuthBloc>();
    authBloc.add(CheckAuthEvent());

    await authBloc.stream.firstWhere(
      (state) => state is! AuthLoading && state is! AuthInitial,
    );

    final authState = authBloc.state;
    if (authState is AuthSuccess) {
      if (!mounted) return;
      context.read<AppUserCubit>().setUser(authState.user);

      if (!mounted) return;
      Get.offAllNamed(AppRoutes.dashboard);
    } else {
      await AuthStorage.clearAccessToken();
      await AuthStorage.clearRefreshToken();
      if (!mounted) return;
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
