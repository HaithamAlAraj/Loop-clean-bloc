import '../state_management/scan_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReceiptScannerScreen extends StatefulWidget {
  const ReceiptScannerScreen({super.key});

  @override
  State<ReceiptScannerScreen> createState() => _ReceiptScannerScreenState();
}

class _ReceiptScannerScreenState extends State<ReceiptScannerScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ScanBloc>().add(PickReceiptImage());
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold();
  }
}
