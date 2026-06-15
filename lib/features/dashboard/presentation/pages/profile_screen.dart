import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import '../../../../core/common/cubit/app_user_cubit.dart';
import '../../../../core/common/widgets/profile_header.dart';
import '../../../../core/common/widgets/profile_menu_row.dart';
import '../../../../core/themes/color_palette.dart';
import '../../../auth/presentation/state_management/auth_bloc.dart';
import '../../../profile/presentation/pages/edit_user_screen.dart';
import '../../../profile/presentation/pages/settings_screen.dart';
import '../../../profile/presentation/pages/support_screen.dart';
import 'package:sizer/sizer.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppUserCubit, AppUserState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          backgroundColor: ColorPalette.primary,
          toolbarHeight: 7.h,
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              onPressed: () => Get.to(() => const EditUserScreen()),
              icon: const Icon(Icons.edit, color: Colors.white),
            ),
            SizedBox(width: 1.w),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (state.user != null) ProfileHeader(user: state.user!),
                  SizedBox(height: 3.5.h),

                  ProfileMenuRow(
                    left: 'Settings',
                    right: '',
                    onTap: () => Get.to(() => const SettingsScreen()),
                  ),
                  SizedBox(height: 10),
                  ProfileMenuRow(
                    left: 'Help and Support',
                    right: '',
                    onTap: () => Get.to(() => const SupportScreen()),
                  ),
                ],
              ),
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () => context.read<AuthBloc>().add(LogoutRequested()),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.withValues(alpha: 0.85),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.logout),
              label: const Text('Log out'),
            ),
            SizedBox(height: 3.h),
          ],
        ),
      ),
    );
  }
}
