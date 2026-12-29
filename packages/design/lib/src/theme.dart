import 'package:material_ui/material_ui.dart';

import 'colors.dart';
import 'shop_color.dart';

ThemeData fonkhanaTheme([ShopColor color = ShopColor.blue]) {
  const family = 'packages/fonkhana_design/IBMPlexSansArabic';
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  const button = Size(64, 46);
  return ThemeData(
    fontFamily: family,
    colorScheme: ColorScheme.fromSeed(seedColor: color.action).copyWith(
      primary: color.action,
      // The side menu, and messages over the page.
      inverseSurface: color.side,
      onInverseSurface: Colors.white,
      onPrimary: Colors.white,
      surface: HColors.surface,
      onSurface: HColors.text,
      onSurfaceVariant: HColors.muted,
      outline: HColors.muted,
      outlineVariant: HColors.rule,
      error: HColors.moneyOut,
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
      titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      bodyMedium: TextStyle(fontSize: 15),
      labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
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
