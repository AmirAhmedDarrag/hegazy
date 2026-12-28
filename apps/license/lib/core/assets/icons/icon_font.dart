// When adding IconData, add: import 'package:flutter/material.dart';

/// Icon font (custom icon set).
/// Add font in pubspec → fonts → family: AppIcons
/// Use: Icon(IconFont.home, size: 24)
class IconFont {
  IconFont._();

  /// Use with [IconData] when you add icons (pubspec `fonts` family must match).
  static const String fontFamily = 'AppIcons';

  // Add IconData as needed (codepoint from .ttf):
  // static const home = IconData(0xe900, fontFamily: fontFamily);
  // static const search = IconData(0xe901, fontFamily: fontFamily);
}
