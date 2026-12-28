import 'package:flutter/material.dart';

import '../../assets/fonts/app_fonts.dart';
import '../../settings/app_locales.dart';

/// Locale-aware primary font family for [AppTypography].
class TypographyFontFamilies {
  const TypographyFontFamilies({required this.family});

  final String family;

  static const TypographyFontFamilies latin = TypographyFontFamilies(
    family: AppFonts.latin,
  );

  static const TypographyFontFamilies arabic = TypographyFontFamilies(
    family: AppFonts.arabic,
  );

  static TypographyFontFamilies forLocale(Locale locale) =>
      AppLocales.isArabic(locale) ? arabic : latin;
}
