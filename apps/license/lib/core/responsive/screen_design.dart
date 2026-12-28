import 'dart:ui';

/// Figma / design reference size for [ScreenUtilInit].
///
/// Keep design dimensions in one place instead of magic numbers in [App].
abstract final class ScreenDesign {
  static const double width = 375;
  static const double height = 812;

  static const Size size = Size(width, height);
}
