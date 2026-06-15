import '../../../../core/themes/color_palette.dart';
import '../../../scan/presentation/pages/qr_scanner_screen.dart';
import '../../../scan/presentation/pages/receipt_scanner_screen.dart';
import '../widgets/scan_choice.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorPalette.primary,
        toolbarHeight: 1.h,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 10.w),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScanChoice(
                icon: Icons.qr_code_2_rounded,
                text: "Scan QR Code",
                onTap: () => Get.to(() => const QrScannerScreen()),
              ),
              SizedBox(height: 2.h),
              ScanChoice(
                icon: Icons.receipt_long,
                text: "Scan Receipt",
                onTap: () => Get.to(() => const ReceiptScannerScreen()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
