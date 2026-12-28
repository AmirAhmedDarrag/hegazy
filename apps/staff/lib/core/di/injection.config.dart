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
import 'package:hegazy_staff/core/auth/auth_event_bus.dart' as _i334;
import 'package:hegazy_staff/core/auth/authentication_service.dart' as _i1055;
import 'package:hegazy_staff/core/di/network_module.dart' as _i663;
import 'package:hegazy_staff/core/di/storage_module.dart' as _i394;
import 'package:hegazy_staff/core/localization/localization_service.dart'
    as _i529;
import 'package:hegazy_staff/core/network/interceptors/auth_interceptor.dart'
    as _i399;
import 'package:hegazy_staff/core/network/interceptors/error_interceptor.dart'
    as _i872;
import 'package:hegazy_staff/core/network/refresh_token_service.dart' as _i273;
import 'package:hegazy_staff/core/overlays/overlay_manager.dart' as _i970;
import 'package:hegazy_staff/core/overlays/toast_manager.dart' as _i260;
import 'package:hegazy_staff/core/settings/app_settings_cubit.dart' as _i315;
import 'package:hegazy_staff/core/storage/app_preferences_storage.dart'
    as _i355;
import 'package:hegazy_staff/core/storage/preferences_storage.dart' as _i295;
import 'package:hegazy_staff/core/storage/secure_data_storage.dart' as _i123;
import 'package:hegazy_staff/core/storage/secure_storage.dart' as _i356;
import 'package:hegazy_staff/core/theme/theme_service.dart' as _i824;
import 'package:hegazy_staff/features/splash/splash_cubit.dart' as _i849;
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
    gh.factory<_i849.SplashCubit>(() => _i849.SplashCubit());
    gh.lazySingleton<_i334.AuthEventBus>(() => _i334.AuthEventBus());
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
    gh.lazySingleton<_i970.OverlayManager>(() => _i970.OverlayManager());
    gh.lazySingleton<_i260.ToastManager>(() => _i260.ToastManager());
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.refreshDio(),
      instanceName: 'refreshDio',
    );
    gh.lazySingleton<_i123.SecureDataStorage>(
      () => _i356.SecureStorage(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i273.RefreshTokenService>(
      () => _i273.RefreshTokenService(
        gh<_i361.Dio>(instanceName: 'refreshDio'),
        gh<_i123.SecureDataStorage>(),
      ),
    );
    gh.lazySingleton<_i355.AppPreferencesStorage>(
      () => _i295.PreferencesStorage(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i1055.AuthenticationService>(
      () => _i1055.AuthenticationServiceImpl(gh<_i123.SecureDataStorage>()),
    );
    gh.lazySingleton<_i529.LocalizationService>(
      () => _i529.LocalizationService(gh<_i355.AppPreferencesStorage>()),
    );
    gh.lazySingleton<_i824.ThemeService>(
      () => _i824.ThemeService(gh<_i355.AppPreferencesStorage>()),
    );
    gh.factory<_i315.AppSettingsCubit>(
      () => _i315.AppSettingsCubit(
        gh<_i529.LocalizationService>(),
        gh<_i824.ThemeService>(),
      ),
    );
    gh.lazySingleton<_i872.ErrorInterceptor>(
      () => _i872.ErrorInterceptor(
        gh<_i273.RefreshTokenService>(),
        gh<_i334.AuthEventBus>(),
      ),
    );
    gh.lazySingleton<_i399.AuthInterceptor>(
      () => _i399.AuthInterceptor(
        gh<_i123.SecureDataStorage>(),
        gh<_i529.LocalizationService>(),
      ),
    );
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.dio(
        gh<_i399.AuthInterceptor>(),
        gh<_i872.ErrorInterceptor>(),
        gh<_i349.AppDioLoggingInterceptor>(),
      ),
    );
    return this;
  }
}

class _$NetworkModule extends _i663.NetworkModule {}

class _$StorageModule extends _i394.StorageModule {}
