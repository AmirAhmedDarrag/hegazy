import 'package:flutter/material.dart';

/// Generic [ColorFilter] for tinting SVG / PNG assets.
class AppColorFilter {
  AppColorFilter._();

  static ColorFilter tint(Color color, {BlendMode mode = BlendMode.srcIn}) =>
      ColorFilter.mode(color, mode);
}
