import 'app_message_key.dart';

/// Maps string keys (server or [NetworkErrorKeys]) to [AppMessageKey].
///
/// Used in data/network layer when building [NetworkFailure], and when parsing
/// server response messageKey. Keeps domain/presentation free of raw strings.
extension AppMessageKeyParser on String {
  AppMessageKey toAppMessageKey() {
    switch (this) {
      case 'sessionExpired':
        return AppMessageKey.sessionExpired;
      case 'connectionTimeout':
        return AppMessageKey.connectionTimeout;
      case 'requestCancelled':
        return AppMessageKey.requestCancelled;
      case 'noInternet':
        return AppMessageKey.noInternet;
      case 'notFound':
        return AppMessageKey.notFound;
      case 'invalidResponseFormat':
        return AppMessageKey.invalidResponseFormat;
      case 'unexpectedNetworkError':
        return AppMessageKey.unexpectedNetworkError;
      case 'unknownError':
      case 'unknown error':
        return AppMessageKey.unknownServerError;
      case 'ACCESS_TOKEN_EXPIRED':
        return AppMessageKey.sessionExpired;

      default:
        return AppMessageKey.unknown;
    }
  }
}
