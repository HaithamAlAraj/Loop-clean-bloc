import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NavigationService {
  Future<T?> to<T>(Widget page, {bool? opaque}) =>
      (Get.to(() => page, opaque: opaque) as Future<T?>?) ?? Future<T?>.value(null);

  Future<T?> offAll<T>(Widget page) =>
      (Get.offAll(() => page) as Future<T?>?) ?? Future<T?>.value(null);

  void back<T>([T? result]) => Get.back(result: result);

  Future<T?> dialog<T>(
    Widget dialog, {
    bool barrierDismissible = true,
  }) =>
      Get.dialog(dialog, barrierDismissible: barrierDismissible);

  void snackbar(
    String title,
    String message, {
    Color? backgroundColor,
    Color? colorText,
    Duration? duration,
  }) {
    Get.closeAllSnackbars();
    Get.snackbar(
      title,
      message,
      backgroundColor: backgroundColor,
      colorText: colorText,
      duration: duration,
    );
  }

  void closeAllSnackbars() => Get.closeAllSnackbars();
}
