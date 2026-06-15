import 'package:flutter/material.dart';
import 'package:loop_clean/core/themes/color_palette.dart';
import 'package:loop_clean/core/common/domain/entities/user.dart';
import 'package:sizer/sizer.dart';

class ProfileHeader extends StatelessWidget {
  final User user;

  const ProfileHeader({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final fullName = '${user.firstName} ${user.lastName}'.trim();
    final initial = fullName.isNotEmpty
        ? fullName[0].toUpperCase()
        : user.email.isNotEmpty
        ? user.email[0].toUpperCase()
        : '?';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 14.w,
          backgroundColor: Colors.grey.shade300,
          child: Text(
            initial,
            style: TextStyle(
              fontSize: 28.sp,
              fontWeight: FontWeight.bold,
              color: ColorPalette.primary,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          fullName.isNotEmpty ? fullName : user.email,
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          fullName.isNotEmpty
              ? '@${fullName.replaceAll(RegExp(r'\s+'), '')}'
              : user.email,
          style: TextStyle(
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w500,
            fontSize: 16.sp,
          ),
        ),
      ],
    );
  }
}
