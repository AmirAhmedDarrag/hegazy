import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@module
abstract class StorageModule {
  @lazySingleton
  FlutterSecureStorage secureStorageInstance() => const FlutterSecureStorage();

  @preResolve
  @lazySingleton
  Future<SharedPreferences> sharedPreferencesInstance() async =>
      await SharedPreferences.getInstance();
}
