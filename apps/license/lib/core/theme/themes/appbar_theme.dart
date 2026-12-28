import 'package:flutter/material.dart';

import 'text_theme.dart';

/// Builds [AppBarTheme] for [ThemeData.appBarTheme].
class AppThemeAppBar {
  AppThemeAppBar._();

  static AppBarTheme build(
    ColorScheme colorScheme,
    AppTextStyles appTextStyles,
  ) {
    return AppBarTheme(
      elevation: 0,
      centerTitle: false,
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      iconTheme: IconThemeData(color: colorScheme.onPrimary),
      surfaceTintColor: Colors.transparent,
      titleTextStyle: appTextStyles.titleMediumOnPrimary,
      toolbarTextStyle: appTextStyles.bodyMediumOnPrimary,
    );
  }
}
