/// Keys for [SecureStorage] (sensitive data).
enum StorageKey {
  token,
  refreshToken,
  userId,
  signingKey,
  customers;

  String get value => name;
}

/// Keys for [PreferencesStorage] (non-sensitive app preferences).
enum PreferencesKey {
  appLocale,
  themeMode;

  String get value => name;
}
