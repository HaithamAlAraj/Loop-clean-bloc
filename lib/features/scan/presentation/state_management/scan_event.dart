part of 'scan_bloc.dart';

sealed class ScanEvent {}

final class ScanQrCode extends ScanEvent {
  final String rawValue;
  ScanQrCode(this.rawValue);
}

final class PickReceiptImage extends ScanEvent {}
