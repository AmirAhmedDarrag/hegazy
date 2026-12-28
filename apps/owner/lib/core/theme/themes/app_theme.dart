import 'package:flutter/material.dart';

import '../foundations/typography.dart';
import '../primitives/color_primitives.dart';
import '../tokens/colors.dart';
import 'appbar_theme.dart';
import 'card_theme.dart';
import 'text_theme.dart';

/// Global [ThemeData] for light and dark modes.
///
/// [AppColors] and [AppTextStyles] are registered on [ThemeData.extensions].
class AppTheme {
  AppTheme._();

  static ColorScheme get _lightColorScheme => const ColorScheme.light(
    primary: Color(0xFF2A45B8),
    onPrimary: ColorPrimitives.white,
    primaryContainer: Color(0xFF2FBF71),
    onPrimaryContainer: ColorPrimitives.white,
    secondary: Color(0xFF2FBF71),
    onSecondary: ColorPrimitives.white,
    secondaryContainer: Color(0xFF2FBF71),
    onSecondaryContainer: ColorPrimitives.white,
    error: ColorPrimitives.red500,
    onError: ColorPrimitives.white,
    errorContainer: ColorPrimitives.red500,
    onErrorContainer: ColorPrimitives.white,
    surface: ColorPrimitives.white,
    onSurface: ColorPrimitives.gray900,
    outline: ColorPrimitives.gray200,
    outlineVariant: ColorPrimitives.gray200,
  );

  static ColorScheme get _darkColorScheme => const ColorScheme.dark(
    primary: Color(0xFF2A45B8),
    onPrimary: ColorPrimitives.white,
    primaryContainer: Color(0xFF2FBF71),
    onPrimaryContainer: ColorPrimitives.white,
    secondary: Color(0xFF2FBF71),
    onSecondary: ColorPrimitives.white,
    secondaryContainer: Color(0xFF2FBF71),
    onSecondaryContainer: ColorPrimitives.white,
    error: ColorPrimitives.red500,
    onError: ColorPrimitives.white,
    errorContainer: ColorPrimitives.red500,
    onErrorContainer: ColorPrimitives.white,
    surface: ColorPrimitives.surfaceDark,
    onSurface: ColorPrimitives.textOnDark,
    outline: ColorPrimitives.gray700,
    outlineVariant: ColorPrimitives.gray700,
  );

  /// [shop] is the colour the shop chose for its own.
  static ThemeData light(Locale locale, {Color? shop}) => _buildTheme(
    brightness: Brightness.light,
    colorScheme: _lightColorScheme.copyWith(primary: shop),
    appColors: AppColors.light,
    locale: locale,
  );

  static ThemeData dark(Locale locale, {Color? shop}) => _buildTheme(
    brightness: Brightness.dark,
    colorScheme: _darkColorScheme.copyWith(primary: shop),
    appColors: AppColors.dark,
    locale: locale,
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required AppColors appColors,
    required Locale locale,
  }) {
    final textTheme = _buildTextTheme(colorScheme, locale);
    final appTextStyles = AppTextStyles.fromTheme(textTheme, colorScheme);
    return ThemeData(
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[appColors, appTextStyles],
      disabledColor: appColors.disabled,
      appBarTheme: AppThemeAppBar.build(colorScheme, appTextStyles),
      cardTheme: AppThemeCard.build(colorScheme, appColors),
    );
  }

  static TextTheme _buildTextTheme(ColorScheme colorScheme, Locale locale) {
    final typography = AppTypography.forLocale(locale);

    TextStyle onSurface(TextStyle style) =>
        style.copyWith(color: colorScheme.onSurface);

    return TextTheme(
      displayLarge: onSurface(typography.displayLarge),
      displayMedium: onSurface(typography.displayMedium),
      displaySmall: onSurface(typography.displaySmall),
      headlineLarge: onSurface(typography.headlineLarge),
      headlineMedium: onSurface(typography.headlineMedium),
      headlineSmall: onSurface(typography.headlineSmall),
      titleLarge: onSurface(typography.titleLarge),
      titleMedium: onSurface(typography.titleMedium),
      titleSmall: onSurface(typography.titleSmall),
      bodyLarge: onSurface(typography.bodyLarge),
      bodyMedium: onSurface(typography.bodyMedium),
      bodySmall: onSurface(typography.bodySmall),
      labelLarge: onSurface(typography.labelLarge),
      labelMedium: onSurface(typography.labelMedium),
      labelSmall: onSurface(typography.labelSmall),
    );
  }
}
