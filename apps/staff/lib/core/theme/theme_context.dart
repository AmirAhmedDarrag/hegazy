import 'package:flutter/material.dart';

import 'tokens/colors.dart';
import 'themes/text_theme.dart';

/// Access [ColorScheme], [TextTheme], [AppColors], and [AppTextStyles] without [BuildContext].
/// Use when you have no context (e.g. ToastManager). Must call [setFrom] in MaterialApp.builder.
class ThemeContext {
  ThemeContext._();

  static ColorScheme? _colorScheme;
  static TextTheme? _textTheme;
  static AppColors? _appColors;
  static AppTextStyles? _textStyles;

  static void setFrom(BuildContext context) {
    final theme = Theme.of(context);
    _colorScheme = theme.colorScheme;
    _textTheme = theme.textTheme;
    _appColors = theme.extension<AppColors>();
    _textStyles = theme.extension<AppTextStyles>();
    assert(_appColors != null, 'AppColors missing on ThemeData.extensions.');
    assert(
      _textStyles != null,
      'AppTextStyles missing on ThemeData.extensions.',
    );
  }

  static ColorScheme get colorScheme {
    assert(
      _colorScheme != null,
      'ThemeContext not set. Call setFrom in MaterialApp.builder.',
    );
    return _colorScheme!;
  }

  static TextTheme get textTheme {
    assert(
      _textTheme != null,
      'ThemeContext not set. Call setFrom in MaterialApp.builder.',
    );
    return _textTheme!;
  }

  static AppColors get appColors {
    assert(
      _appColors != null,
      'ThemeContext not set. Call setFrom in MaterialApp.builder.',
    );
    return _appColors!;
  }

  static AppTextStyles get textStyles {
    assert(
      _textStyles != null,
      'ThemeContext not set. Call setFrom in MaterialApp.builder.',
    );
    return _textStyles!;
  }
}
