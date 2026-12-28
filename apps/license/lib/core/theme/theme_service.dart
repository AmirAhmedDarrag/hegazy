import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../storage/app_preferences_storage.dart';

@lazySingleton
class ThemeService {
  ThemeService(this._prefs);

  final AppPreferencesStorage _prefs;

  ThemeMode _themeMode = .system;
  bool _loaded = false;

  ThemeMode get themeMode {
    if (!_loaded) _load();
    return _themeMode;
  }

  void _load() {
    _loaded = true;
    final saved = _prefs.themeMode;
    _themeMode = ThemeMode.values.firstWhere(
      (m) => m.toString() == saved,
      orElse: () => .light, // Should be @{ThemeMode.system}
    );
  }

  /// Load saved preference — call once after DI if you need to read before first themeMode access.
  void init() => _load();

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.setThemeMode(mode.toString());
  }

  Future<void> toggle() async {
    final next = _themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
    await setThemeMode(next);
  }
}
