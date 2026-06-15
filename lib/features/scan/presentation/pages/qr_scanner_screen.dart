import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:loop_clean/features/dashboard/presentation/state_management/dashboard_bloc.dart';
import '../state_management/scan_bloc.dart';

class QrScannerScreen extends StatelessWidget {
  const QrScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<ScanBloc, ScanState>(
      listenWhen: (previous, current) =>
          current is ScanSuccess && previous is! ScanSuccess,
      listener: (context, state) {
        if (state is ScanSuccess) {
          context.read<DashboardBloc>().add(RefreshUserStamps());
          final isCompleted = state.scanResult['isCompleted'] == true;
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              icon: Icon(
                isCompleted ? Icons.celebration : Icons.check_circle,
                color: Colors.green,
                size: 56,
              ),
              title: Text(
                isCompleted ? 'Stamp Completed' : 'Stamp Collected',
                textAlign: TextAlign.center,
              ),
              content: Text(
                'Counter: ${state.scanResult['stampsCounter']}',
                textAlign: TextAlign.center,
              ),
              actions: [
                Center(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          );
        }
      },
      child: Scaffold(
        body: MobileScanner(
          controller: MobileScannerController(
            detectionSpeed: DetectionSpeed.noDuplicates,
            returnImage: true,
          ),
          onDetect: (capture) {
            final List<Barcode> barcodes = capture.barcodes;
            for (final barcode in barcodes) {
              final rawValue = barcode.rawValue;
              if (rawValue == null) continue;
              context.read<ScanBloc>().add(ScanQrCode(rawValue));
            }
          },
        ),
      ),
    );
  }
}
