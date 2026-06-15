import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:loop_clean/core/common/cubit/app_user_cubit.dart';
import 'package:loop_clean/core/network/api_url.dart';
import 'package:loop_clean/core/services/navigation_service.dart';
import 'package:loop_clean/features/scan/domain/usecases/process_receipt_ocr.dart';
import 'package:loop_clean/features/scan/domain/usecases/scan_qr.dart';
part 'scan_event.dart';
part 'scan_state.dart';

class ScanBloc extends Bloc<ScanEvent, ScanState> {
  final ImagePicker picker;
  final ProcessReceiptOcrUseCase _processReceiptOcrUseCase;
  final ScanQrUseCase _scanQrUseCase;
  final NavigationService _navigationService;
  final AppUserCubit _appUserCubit;

  ScanBloc({
    required ProcessReceiptOcrUseCase processReceiptOcrUseCase,
    required ScanQrUseCase scanQrUseCase,
    required NavigationService navigationService,
    required AppUserCubit appUserCubit,
    ImagePicker? picker,
  }) : picker = picker ?? ImagePicker(),
       _processReceiptOcrUseCase = processReceiptOcrUseCase,
       _scanQrUseCase = scanQrUseCase,
       _navigationService = navigationService,
       _appUserCubit = appUserCubit,
       super(ScanInitial()) {
    on<ScanEvent>((_, emit) => emit(ScanLoading()));
    on<ScanQrCode>(_onScanQr);
    on<PickReceiptImage>(_onPickImage);
  }

  void _syncUserFromData(Map<String, dynamic> data) {
    final current = _appUserCubit.currentUser;
    if (current == null) return;
    final points = data['points'];
    if (points != null) {
      _appUserCubit.setUser(
        current.copyWith(points: (points as num).toDouble()),
      );
    }
  }

  Future<void> _onScanQr(ScanQrCode event, Emitter<ScanState> emit) async {
    emit(ScanLoading());
    final response = await _scanQrUseCase.call(event.rawValue);
    if (response["success"]) {
      final data = response["data"] as Map<String, dynamic>;
      _syncUserFromData(data);
      _navigationService.back();
      emit(ScanSuccess(data, shouldRefreshStamps: true));
    } else {
      _navigationService.back();
      emit(ScanFailure('Failed to process QR'));
      _navigationService.snackbar('Error', 'Failed to process QR');
    }
  }

  Future<void> _onPickImage(
    PickReceiptImage event,
    Emitter<ScanState> emit,
  ) async {
    emit(ScanLoading());
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      final image = File(pickedFile.path);
      final bytes = await image.readAsBytes();
      try {
        final data = await _processReceiptOcrUseCase.call(
          ApiUrl.defaultMallId,
          pickedFile.name,
          bytes,
        );
        _navigationService.back();
        if (data["success"]) {
          final result = data["data"] as Map<String, dynamic>;
          _syncUserFromData(result);
          _navigationService.snackbar(
            '✅ Receipt Accepted',
            'Merchant: ${result['merchantName'] ?? 'Unknown'}',
            backgroundColor: Colors.green.shade100,
            colorText: Colors.green.shade900,
            duration: const Duration(seconds: 4),
          );
        }
      } catch (_) {
        _navigationService.back();
        _navigationService.snackbar(
          '❌ Receipt Rejected',
          'Failed to process receipt. Try again.',
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade900,
          duration: const Duration(seconds: 4),
        );
      }
    }
    emit(ScanInitial());
  }
}
