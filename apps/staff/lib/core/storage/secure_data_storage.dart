/// Abstraction for secure key-value storage (tokens, user id).
///
/// Implemented by [SecureStorage]. Use this in auth/session code so tests can mock.
abstract class SecureDataStorage {
  Future<String?> getAccessToken();
  Future<void> setAccessToken(String? token);

  Future<String?> getRefreshToken();
  Future<void> setRefreshToken(String? refreshToken);

  Future<String?> getUserId();
  Future<void> setUserId(String? userId);

  /// What the connection to the shop's computer keeps: how to find it, and an
  /// operation whose answer was lost. Null forgets it.
  Future<String?> getLink(String key);
  Future<void> setLink(String key, String? value);
}
