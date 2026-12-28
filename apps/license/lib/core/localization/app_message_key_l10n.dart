import 'app_l10n.dart';
import 'app_message_key.dart';

/// Presentation: maps [AppMessageKey] to translated string from ARB via [l10n].
///
/// No [BuildContext]; uses [AppL10n.current]. Use in UI:
/// `failure.messageKey.toAppMessageKey().translated`
extension AppMessageKeyLocalization on AppMessageKey {
  String get translated {
    final l10n = AppL10n.current;
    switch (this) {
      case AppMessageKey.sessionExpired:
        return l10n.sessionExpired;
      case AppMessageKey.connectionTimeout:
        return l10n.connectionTimeout;
      case AppMessageKey.requestCancelled:
        return l10n.requestCancelled;
      case AppMessageKey.noInternet:
        return l10n.noInternet;
      case AppMessageKey.notFound:
        return l10n.notFound;
      case AppMessageKey.invalidResponseFormat:
        return l10n.invalidResponseFormat;
      case AppMessageKey.unexpectedNetworkError:
        return l10n.unexpectedNetworkError;
      case AppMessageKey.unknownServerError:
        return l10n.unknownServerError;
      case AppMessageKey.errorGeneric:
      case AppMessageKey.unknown:
        return l10n.errorGeneric;
    }
  }
}
