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

  /// The license signing key, sealed with the app password.
  Future<String?> getSigningKey();
  Future<void> setSigningKey(String value);

  Future<String?> getCustomers();
  Future<void> setCustomers(String value);
}
