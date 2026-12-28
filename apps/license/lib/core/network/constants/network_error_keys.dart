/// Constants for network/API error message keys.
///
/// Use in [NetworkException]. UI shows translated message via [l10n]:
/// e.g. `l10n.sessionExpired`, `l10n.connectionTimeout`.
abstract class NetworkErrorKeys {
  NetworkErrorKeys._();

  // ── Error interceptor (network / auth) ─────────────────────────────────
  /// 401 or session invalid.
  static const String sessionExpired = 'sessionExpired';

  /// Connection / send / receive timeout.
  static const String connectionTimeout = 'connectionTimeout';

  /// Request was cancelled.
  static const String requestCancelled = 'requestCancelled';

  /// No internet / connection error.
  static const String noInternet = 'noInternet';

  // ── RemoteDataSource.safeApiCall ─────────────────────────────────────
  /// Response body is not a valid map.
  static const String invalidResponseFormat = 'invalidResponseFormat';

  /// Dio failed without a known [AppException].
  static const String unexpectedNetworkError = 'unexpectedNetworkError';

  /// Backend 401 body code: only in this case we call refresh (not for wrong login etc.).
  static const String accessTokenExpired = 'ACCESS_TOKEN_EXPIRED';

  /// Dio failed with an unknown server error [AppException].
  static const String unknownError = 'unknown error';

  /// HTTP 404 — resource not found.
  static const String notFound = 'notFound';
}
