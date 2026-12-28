import 'package:material_ui/material_ui.dart';

import 'colors.dart';

ThemeData hegazyTheme() {
  const family = 'packages/hegazy_design/IBMPlexSansArabic';
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  const button = Size(64, 46);
  return ThemeData(
    fontFamily: family,
    colorScheme: ColorScheme.fromSeed(seedColor: HColors.action).copyWith(
      primary: HColors.action,
      onPrimary: Colors.white,
      surface: HColors.surface,
      onSurface: HColors.text,
      onSurfaceVariant: HColors.muted,
      outline: HColors.muted,
      outlineVariant: HColors.rule,
      error: HColors.moneyOut,
    ),
    scaffoldBackgroundColor: HColors.page,
    dividerColor: HColors.rule,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: button, shape: shape),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: button, shape: shape),
    ),
    // Narrow, so that it does not cover the side menu.
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      width: 380,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: HColors.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}
