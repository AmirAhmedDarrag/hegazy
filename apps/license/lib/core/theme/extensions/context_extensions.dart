import 'package:flutter/material.dart';

import '../tokens/colors.dart';
import '../themes/text_theme.dart';
import 'gradient_manager.dart';

/// Access theme, dimensions, and [GradientManager] from [BuildContext].
extension ContextExtension on BuildContext {
  /// Theme ####################################################################
  ThemeData get theme => Theme.of(this);

  ColorScheme get colorScheme => theme.colorScheme;

  TextTheme get textTheme => theme.textTheme;

  AppColors get appColors {
    final colors = theme.extension<AppColors>();
    assert(
      colors != null,
      'Register AppColors in ThemeData.extensions (see AppTheme).',
    );
    return colors!;
  }

  AppTextStyles get textStyles {
    final styles = theme.extension<AppTextStyles>();
    assert(
      styles != null,
      'Register AppTextStyles in ThemeData.extensions (see AppTheme).',
    );
    return styles!;
  }

  GradientManager get gradients =>
      GradientManager(colorScheme: colorScheme, appColors: appColors);

  /// Dimension ################################################################
  double get width => MediaQuery.of(this).size.width;

  double get height => MediaQuery.of(this).size.height;
}

/// Extra colors for buttons derived from [ColorScheme].
extension ColorSchemeButton on ColorScheme {
  Color get buttonDisabledBackground => onSurface.withValues(alpha: 0.12);
}
