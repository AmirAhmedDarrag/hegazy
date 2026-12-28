import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../localization/localization_service.dart';
import '../theme/theme_service.dart';
import 'app_locales.dart';

/// App-wide settings: locale and theme. Change without restart.
class AppSettingsState {
  const AppSettingsState({required this.locale, required this.themeMode});

  final Locale locale;
  final ThemeMode themeMode;

  static const supportedLocales = AppLocales.supportedLocales;
}

/// Cubit for app settings — locale and theme. Persists via [LocalizationService]
/// and [ThemeService]. Application layer — does not extend [BaseCubit].
@injectable
class AppSettingsCubit extends Cubit<AppSettingsState> {
  AppSettingsCubit(this._localization, this._theme)
    : super(
        AppSettingsState(
          locale: _localization.getCurrentLocale(),
          themeMode: _theme.themeMode,
        ),
      );

  final LocalizationService _localization;
  final ThemeService _theme;

  /// Load saved settings — call once after creation.
  void init() {
    emit(
      AppSettingsState(
        locale: _localization.getCurrentLocale(),
        themeMode: _theme.themeMode,
      ),
    );
  }

  bool get isEnglish => AppLocales.isEnglish(state.locale);

  Future<void> changeLocale(Locale locale) async {
    await _localization.changeLocale(locale);
    emit(state.copyWith(locale: locale));
  }

  Future<void> changeThemeMode(ThemeMode mode) async {
    await _theme.setThemeMode(mode);
    emit(state.copyWith(themeMode: mode));
  }

  /// Cycles [AppSettingsState.supportedLocales] in order.
  Future<void> toggleLocale() async {
    final supported = AppSettingsState.supportedLocales;
    final current = state.locale;
    final idx = supported.indexWhere(
      (l) =>
          l.languageCode == current.languageCode &&
          (l.countryCode ?? '') == (current.countryCode ?? ''),
    );
    final next = supported[(idx < 0 ? 0 : idx + 1) % supported.length];
    await changeLocale(next);
  }

  /// Cycles theme: light → dark → light; system → light first.
  Future<void> toggleThemeMode() async {
    final next = switch (state.themeMode) {
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.light,
      ThemeMode.system => ThemeMode.light,
    };
    await changeThemeMode(next);
  }
}

extension _AppSettingsStateX on AppSettingsState {
  AppSettingsState copyWith({Locale? locale, ThemeMode? themeMode}) =>
      AppSettingsState(
        locale: locale ?? this.locale,
        themeMode: themeMode ?? this.themeMode,
      );
}
