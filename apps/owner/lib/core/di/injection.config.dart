// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:app_dio_logger/app_dio_logger.dart' as _i349;
import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:hegazy_owner/core/auth/auth_event_bus.dart' as _i264;
import 'package:hegazy_owner/core/auth/authentication_service.dart' as _i963;
import 'package:hegazy_owner/core/di/network_module.dart' as _i83;
import 'package:hegazy_owner/core/di/storage_module.dart' as _i87;
import 'package:hegazy_owner/core/localization/localization_service.dart'
    as _i183;
import 'package:hegazy_owner/core/network/interceptors/auth_interceptor.dart'
    as _i845;
import 'package:hegazy_owner/core/network/interceptors/error_interceptor.dart'
    as _i384;
import 'package:hegazy_owner/core/network/refresh_token_service.dart' as _i244;
import 'package:hegazy_owner/core/overlays/overlay_manager.dart' as _i305;
import 'package:hegazy_owner/core/overlays/toast_manager.dart' as _i815;
import 'package:hegazy_owner/core/settings/app_settings_cubit.dart' as _i717;
import 'package:hegazy_owner/core/storage/app_preferences_storage.dart'
    as _i285;
import 'package:hegazy_owner/core/storage/preferences_storage.dart' as _i580;
import 'package:hegazy_owner/core/storage/secure_data_storage.dart' as _i258;
import 'package:hegazy_owner/core/storage/secure_storage.dart' as _i1001;
import 'package:hegazy_owner/core/theme/theme_service.dart' as _i409;
import 'package:hegazy_owner/features/splash/splash_cubit.dart' as _i404;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final networkModule = _$NetworkModule();
    final storageModule = _$StorageModule();
    gh.factory<_i404.SplashCubit>(() => _i404.SplashCubit());
    gh.lazySingleton<_i264.AuthEventBus>(() => _i264.AuthEventBus());
    gh.lazySingleton<_i349.AppDioLoggingInterceptor>(
      () => networkModule.appDioLoggingInterceptor(),
    );
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => storageModule.secureStorageInstance(),
    );
    await gh.lazySingletonAsync<_i460.SharedPreferences>(
      () => storageModule.sharedPreferencesInstance(),
      preResolve: true,
    );
    gh.lazySingleton<_i305.OverlayManager>(() => _i305.OverlayManager());
    gh.lazySingleton<_i815.ToastManager>(() => _i815.ToastManager());
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.refreshDio(),
      instanceName: 'refreshDio',
    );
    gh.lazySingleton<_i258.SecureDataStorage>(
      () => _i1001.SecureStorage(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i285.AppPreferencesStorage>(
      () => _i580.PreferencesStorage(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i963.AuthenticationService>(
      () => _i963.AuthenticationServiceImpl(gh<_i258.SecureDataStorage>()),
    );
    gh.lazySingleton<_i244.RefreshTokenService>(
      () => _i244.RefreshTokenService(
        gh<_i361.Dio>(instanceName: 'refreshDio'),
        gh<_i258.SecureDataStorage>(),
      ),
    );
    gh.lazySingleton<_i183.LocalizationService>(
      () => _i183.LocalizationService(gh<_i285.AppPreferencesStorage>()),
    );
    gh.lazySingleton<_i409.ThemeService>(
      () => _i409.ThemeService(gh<_i285.AppPreferencesStorage>()),
    );
    gh.factory<_i717.AppSettingsCubit>(
      () => _i717.AppSettingsCubit(
        gh<_i183.LocalizationService>(),
        gh<_i409.ThemeService>(),
      ),
    );
    gh.lazySingleton<_i384.ErrorInterceptor>(
      () => _i384.ErrorInterceptor(
        gh<_i244.RefreshTokenService>(),
        gh<_i264.AuthEventBus>(),
      ),
    );
    gh.lazySingleton<_i845.AuthInterceptor>(
      () => _i845.AuthInterceptor(
        gh<_i258.SecureDataStorage>(),
        gh<_i183.LocalizationService>(),
      ),
    );
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.dio(
        gh<_i845.AuthInterceptor>(),
        gh<_i384.ErrorInterceptor>(),
        gh<_i349.AppDioLoggingInterceptor>(),
      ),
    );
    return this;
  }
}

class _$NetworkModule extends _i83.NetworkModule {}

class _$StorageModule extends _i87.StorageModule {}
