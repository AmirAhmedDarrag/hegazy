import 'package:flutter/material.dart';

/// Canonical app [Locale] values — single source for settings and localization.
abstract final class AppLocales {
  AppLocales._();

  static const Locale englishLocale = Locale('en', 'US');
  static const Locale arabicLocale = Locale('ar', 'EG');

  static const List<Locale> supportedLocales = [arabicLocale, englishLocale];

  static const Locale defaultLocale = arabicLocale;

  static bool isArabic(Locale locale) =>
      locale.languageCode == arabicLocale.languageCode;

  static bool isEnglish(Locale locale) =>
      locale.languageCode == englishLocale.languageCode;
}
