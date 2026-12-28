import 'package:flutter/material.dart';

import '../primitives/color_primitives.dart';

/// Stable semantic colors mapped from [ColorPrimitives].
///
/// Use for hues and accents that do not change between light and dark.
/// Prefer [ColorScheme] when a slot already exists (e.g. [ColorScheme.secondary]).
/// Widgets must not read [ColorPrimitives] directly.
class SemanticColors {
  SemanticColors._();

  static const Color success = ColorPrimitives.green;
  static const Color onDisabled = ColorPrimitives.white;
  static const Color onDark = ColorPrimitives.white;
}
