/// Message keys that the server or app can send. All have a 1:1 mapping to ARB.
///
/// Use [String.toAppMessageKey] (data layer) and [AppMessageKey.translated] (presentation).
enum AppMessageKey {
  // ── Network / interceptor (from [NetworkErrorKeys]) ─────────────────────
  sessionExpired,
  connectionTimeout,
  requestCancelled,
  noInternet,
  invalidResponseFormat,
  unexpectedNetworkError,
  unknownServerError,
  notFound,

  // ── Fallbacks ───────────────────────────────────────────────────────────
  /// Unknown key or [UnknownFailure]; use [errorGeneric] in UI.
  errorGeneric,
  unknown,
}
