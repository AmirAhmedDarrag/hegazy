import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_preferences_storage.dart';
import 'storage_keys.dart';

@LazySingleton(as: AppPreferencesStorage)
class PreferencesStorage implements AppPreferencesStorage {
  PreferencesStorage(this._prefs);

  final SharedPreferences _prefs;

  @override
  String? get themeMode {
    return _prefs.getString(PreferencesKey.themeMode.value);
  }

  @override
  Future<void> setThemeMode(String? value) async {
    if (value != null) {
      await _prefs.setString(PreferencesKey.themeMode.value, value);
    } else {
      await _prefs.remove(PreferencesKey.themeMode.value);
    }
  }

  @override
  String? get appLocale {
    return _prefs.getString(PreferencesKey.appLocale.value);
  }

  @override
  Future<void> setAppLocale(String? value) async {
    if (value != null) {
      await _prefs.setString(PreferencesKey.appLocale.value, value);
    } else {
      await _prefs.remove(PreferencesKey.appLocale.value);
    }
  }

  ///
  /// Helper Methods ###########################################################
  ///
  String? getString(PreferencesKey key) => _prefs.getString(key.value);

  Future<bool> setString(PreferencesKey key, String value) =>
      _prefs.setString(key.value, value);

  Future<bool> setInt(PreferencesKey key, int value) =>
      _prefs.setInt(key.value, value);

  int? getInt(PreferencesKey key) => _prefs.getInt(key.value);

  Future<bool> setBool(PreferencesKey key, bool value) =>
      _prefs.setBool(key.value, value);

  bool? getBool(PreferencesKey key) => _prefs.getBool(key.value);

  Future<bool> setDouble(PreferencesKey key, double value) =>
      _prefs.setDouble(key.value, value);

  double? getDouble(PreferencesKey key) => _prefs.getDouble(key.value);

  Future<bool> remove(PreferencesKey key) => _prefs.remove(key.value);

  Future<bool> clear() => _prefs.clear();
}
