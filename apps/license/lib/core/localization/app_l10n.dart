import 'package:fonkhana_license/l10n/app_localizations.dart';

/// Global l10n — no context needed. Set at root from [AppSettingsCubit] state.
class AppL10n {
  AppL10n._();

  static AppLocalizations? _current;

  static void setCurrent(AppLocalizations l10n) {
    _current = l10n;
  }

  static AppLocalizations get current {
    assert(
      _current != null,
      'AppL10n not initialized. Set at root in BlocBuilder.',
    );
    return _current!;
  }
}

/// Use: `l10n.login`, `l10n.password` — import this file.
AppLocalizations get l10n => AppL10n.current;
