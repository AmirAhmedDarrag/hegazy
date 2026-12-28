import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import 'secure_data_storage.dart';
import 'storage_keys.dart';

@LazySingleton(as: SecureDataStorage)
class SecureStorage implements SecureDataStorage {
  SecureStorage(this._storage);

  final FlutterSecureStorage _storage;

  String? _cachedToken;
  String? _cachedRefreshToken;
  String? _cachedUserId;

  @override
  Future<String?> getAccessToken() async {
    _cachedToken ??= await read(StorageKey.token);
    return _cachedToken;
  }

  @override
  Future<void> setAccessToken(String? token) async {
    _cachedToken = token;
    if (token != null) {
      await write(StorageKey.token, token);
    } else {
      await delete(StorageKey.token);
    }
  }

  @override
  Future<String?> getRefreshToken() async {
    _cachedRefreshToken ??= await read(StorageKey.refreshToken);
    return _cachedRefreshToken;
  }

  @override
  Future<void> setRefreshToken(String? refreshToken) async {
    _cachedRefreshToken = refreshToken;
    if (refreshToken != null) {
      await write(StorageKey.refreshToken, refreshToken);
    } else {
      await delete(StorageKey.refreshToken);
    }
  }

  @override
  Future<String?> getUserId() async {
    _cachedUserId ??= await read(StorageKey.userId);
    return _cachedUserId;
  }

  @override
  Future<void> setUserId(String? userId) async {
    _cachedUserId = userId;
    if (userId != null) {
      await write(StorageKey.userId, userId);
    } else {
      await delete(StorageKey.userId);
    }
  }

  @override
  Future<String?> getSigningKey() => read(StorageKey.signingKey);

  @override
  Future<void> setSigningKey(String value) =>
      write(StorageKey.signingKey, value);

  @override
  Future<String?> getCustomers() => read(StorageKey.customers);

  @override
  Future<void> setCustomers(String value) => write(StorageKey.customers, value);

  Future<void> write(StorageKey key, String value) =>
      _storage.write(key: key.value, value: value);

  Future<String?> read(StorageKey key) => _storage.read(key: key.value);

  Future<void> delete(StorageKey key) => _storage.delete(key: key.value);

  Future<void> clearAll() => _storage.deleteAll();
}
