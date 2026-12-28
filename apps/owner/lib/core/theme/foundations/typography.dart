import 'package:flutter/material.dart';

import 'font_size.dart';
import '../tokens/typography_font_families.dart';
import '../tokens/typography_tokens.dart';

/// Typography tokens (no colors). Uses [FontSize] for responsive fontSize.
/// Maps 1:1 to Material [TextTheme] roles.
class AppTypography {
  const AppTypography._(this._families);

  final TypographyFontFamilies _families;

  factory AppTypography.forLocale(Locale locale) =>
      AppTypography._(TypographyFontFamilies.forLocale(locale));

  String get _family => _families.family;

  /// Display ##################################################################
  TextStyle get displayLarge => TextStyle(
    fontSize: FontSize.xxxl,
    fontWeight: TypographyTokens.fontWeightBold,
    fontFamily: _family,
  );

  TextStyle get displayMedium => TextStyle(
    fontSize: FontSize.xxxl,
    fontWeight: TypographyTokens.fontWeightBold,
    fontFamily: _family,
  );

  TextStyle get displaySmall => TextStyle(
    fontSize: FontSize.xxl,
    fontWeight: TypographyTokens.fontWeightBold,
    fontFamily: _family,
  );

  /// Headline #################################################################
  TextStyle get headlineLarge => TextStyle(
    fontSize: FontSize.xxxl,
    fontWeight: TypographyTokens.fontWeightSemiBold,
    fontFamily: _family,
  );

  TextStyle get headlineMedium => TextStyle(
    fontSize: FontSize.xxl,
    fontWeight: TypographyTokens.fontWeightSemiBold,
    fontFamily: _family,
  );

  TextStyle get headlineSmall => TextStyle(
    fontSize: FontSize.xl,
    fontWeight: TypographyTokens.fontWeightSemiBold,
    fontFamily: _family,
  );

  /// Title ####################################################################
  TextStyle get titleLarge => TextStyle(
    fontSize: FontSize.xxl,
    fontWeight: TypographyTokens.fontWeightBold,
    fontFamily: _family,
  );

  TextStyle get titleMedium => TextStyle(
    fontSize: FontSize.xl,
    fontWeight: TypographyTokens.fontWeightSemiBold,
    fontFamily: _family,
  );

  TextStyle get titleSmall => TextStyle(
    fontSize: FontSize.lg,
    fontWeight: TypographyTokens.fontWeightMedium,
    fontFamily: _family,
  );

  /// Body #####################################################################
  TextStyle get bodyLarge => TextStyle(
    fontSize: FontSize.lg,
    fontWeight: TypographyTokens.fontWeightRegular,
    fontFamily: _family,
  );

  TextStyle get bodyMedium => TextStyle(
    fontSize: FontSize.md,
    fontWeight: TypographyTokens.fontWeightRegular,
    fontFamily: _family,
  );

  TextStyle get bodySmall => TextStyle(
    fontSize: FontSize.sm,
    fontWeight: TypographyTokens.fontWeightRegular,
    fontFamily: _family,
  );

  /// Label ####################################################################
  TextStyle get labelLarge => TextStyle(
    fontSize: FontSize.md,
    fontWeight: TypographyTokens.fontWeightMedium,
    fontFamily: _family,
  );

  TextStyle get labelMedium => TextStyle(
    fontSize: FontSize.sm,
    fontWeight: TypographyTokens.fontWeightMedium,
    fontFamily: _family,
  );

  TextStyle get labelSmall => TextStyle(
    fontSize: FontSize.xs,
    fontWeight: TypographyTokens.fontWeightSemiBold,
    fontFamily: _family,
  );
}
