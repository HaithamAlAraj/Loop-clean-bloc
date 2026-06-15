part of 'scan_bloc.dart';

sealed class ScanState {}

final class ScanInitial extends ScanState {}

final class ScanLoading extends ScanState {}

final class ScanSuccess extends ScanState {
  final Map<String, dynamic> scanResult;
  final bool shouldRefreshStamps;
  ScanSuccess(this.scanResult, {this.shouldRefreshStamps = false});
}

final class ScanFailure extends ScanState {
  final String message;
  ScanFailure(this.message);
}
