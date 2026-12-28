import 'package:flutter/material.dart';

import '../primitives/color_primitives.dart';

/// Theme-variant colors not covered by [ColorScheme].
///
/// Only add values here when they differ between light and dark
/// (typically neutrals on the white–black spectrum).
/// Stable hues belong in [SemanticColors]; standard roles belong on [ColorScheme].
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({required this.disabled});

  /// Disabled background for buttons (muted primary over surface).
  final Color disabled;

  static AppColors get light => AppColors(
    disabled: Color.alphaBlend(
      ColorPrimitives.orange600.withValues(alpha: 0.20),
      ColorPrimitives.white,
    ),
  );

  static AppColors get dark => AppColors(
    disabled: Color.alphaBlend(
      ColorPrimitives.orange600.withValues(alpha: 0.42),
      ColorPrimitives.surfaceDark,
    ),
  );

  @override
  AppColors copyWith({Color? disabled}) {
    return AppColors(disabled: disabled ?? this.disabled);
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(disabled: Color.lerp(disabled, other.disabled, t)!);
  }
}
