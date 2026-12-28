import 'package:flutter/material.dart';

/// Matches [AppImageSourceType] from app_image_viewer when that module is on.
enum AppImageSourceType { auto, network, file }

class ImageUtil {
  static Future<void> open(
    Object? input, {
    BuildContext? context,
    AppImageSourceType sourceType = AppImageSourceType.auto,
    int initialIndex = 0,
    String? heroTag,
  }) async {
    // app_image_viewer not included; enable need_image_viewer to open viewer.
  }
}
