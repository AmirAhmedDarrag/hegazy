/// Abstraction for app preferences (theme, locale, etc.).
///
/// Implemented by [PreferencesStorage]. Typed API + cache-friendly for tests and DI.
abstract class AppPreferencesStorage {
  String? get themeMode;
  Future<void> setThemeMode(String? value);

  String? get appLocale;
  Future<void> setAppLocale(String? value);
}
