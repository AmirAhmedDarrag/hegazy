import 'package:injectable/injectable.dart';

import '../storage/secure_data_storage.dart';

/// Answers whether the current user has an active persisted session.
abstract class AuthenticationService {
  Future<bool> isLoggedIn();
}

@LazySingleton(as: AuthenticationService)
class AuthenticationServiceImpl implements AuthenticationService {
  AuthenticationServiceImpl(this._secureStorage);

  final SecureDataStorage _secureStorage;

  @override
  Future<bool> isLoggedIn() async {
    final token = await _secureStorage.getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
