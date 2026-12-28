import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../settings/app_locales.dart';
import '../storage/app_preferences_storage.dart';

@lazySingleton
class LocalizationService {
  LocalizationService(this._prefs);

  final AppPreferencesStorage _prefs;

  Locale? _locale;

  static const Locale defaultLocale = AppLocales.defaultLocale;
  static const Locale fallbackLocale = AppLocales.defaultLocale;

  static const List<Locale> supportedLocales = AppLocales.supportedLocales;

  /// Load saved locale — call once after DI (e.g. in main).
  ///
  /// First launch: no preference → Arabic [defaultLocale], persisted so the app
  /// default is `ar` (not device / English template fallback).
  Future<void> init() async {
    final code = _prefs.appLocale;
    if (code != null && code.isNotEmpty) {
      final parts = code.split('_');
      if (parts.length == 2) {
        _locale = Locale(parts[0], parts[1]);
        return;
      }
    }
    _locale = defaultLocale;
    await _prefs.setAppLocale(
      '${defaultLocale.languageCode}_${defaultLocale.countryCode}',
    );
  }

  Locale getCurrentLocale() => _locale ?? defaultLocale;

  Future<void> changeLocale(Locale locale) async {
    _locale = locale;
    await _prefs.setAppLocale('${locale.languageCode}_${locale.countryCode}');
  }

  bool isRtl({Locale? locale}) =>
      AppLocales.isArabic(locale ?? getCurrentLocale());
}
