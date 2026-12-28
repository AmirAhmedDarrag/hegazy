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
import 'package:fonkhana_license/core/auth/auth_event_bus.dart' as _i607;
import 'package:fonkhana_license/core/auth/authentication_service.dart'
    as _i1020;
import 'package:fonkhana_license/core/di/network_module.dart' as _i45;
import 'package:fonkhana_license/core/di/storage_module.dart' as _i907;
import 'package:fonkhana_license/core/localization/localization_service.dart'
    as _i739;
import 'package:fonkhana_license/core/network/interceptors/auth_interceptor.dart'
    as _i375;
import 'package:fonkhana_license/core/network/interceptors/error_interceptor.dart'
    as _i130;
import 'package:fonkhana_license/core/network/refresh_token_service.dart'
    as _i659;
import 'package:fonkhana_license/core/overlays/overlay_manager.dart' as _i968;
import 'package:fonkhana_license/core/overlays/toast_manager.dart' as _i547;
import 'package:fonkhana_license/core/settings/app_settings_cubit.dart'
    as _i356;
import 'package:fonkhana_license/core/storage/app_preferences_storage.dart'
    as _i713;
import 'package:fonkhana_license/core/storage/preferences_storage.dart'
    as _i865;
import 'package:fonkhana_license/core/storage/secure_data_storage.dart'
    as _i289;
import 'package:fonkhana_license/core/storage/secure_storage.dart' as _i189;
import 'package:fonkhana_license/core/theme/theme_service.dart' as _i605;
import 'package:fonkhana_license/features/licenses/data/license_repository_impl.dart'
    as _i355;
import 'package:fonkhana_license/features/licenses/domain/license_repository.dart'
    as _i228;
import 'package:fonkhana_license/features/licenses/presentation/cubits/access_cubit.dart'
    as _i911;
import 'package:fonkhana_license/features/licenses/presentation/cubits/customers_cubit.dart'
    as _i188;
import 'package:fonkhana_license/features/licenses/presentation/cubits/issue_cubit.dart'
    as _i217;
import 'package:fonkhana_license/features/licenses/presentation/cubits/reset_cubit.dart'
    as _i382;
import 'package:fonkhana_license/features/splash/splash_cubit.dart' as _i727;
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
    gh.lazySingleton<_i607.AuthEventBus>(() => _i607.AuthEventBus());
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
    gh.lazySingleton<_i968.OverlayManager>(() => _i968.OverlayManager());
    gh.lazySingleton<_i547.ToastManager>(() => _i547.ToastManager());
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.refreshDio(),
      instanceName: 'refreshDio',
    );
    gh.lazySingleton<_i289.SecureDataStorage>(
      () => _i189.SecureStorage(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i659.RefreshTokenService>(
      () => _i659.RefreshTokenService(
        gh<_i361.Dio>(instanceName: 'refreshDio'),
        gh<_i289.SecureDataStorage>(),
      ),
    );
    gh.lazySingleton<_i1020.AuthenticationService>(
      () => _i1020.AuthenticationServiceImpl(gh<_i289.SecureDataStorage>()),
    );
    gh.lazySingleton<_i130.ErrorInterceptor>(
      () => _i130.ErrorInterceptor(
        gh<_i659.RefreshTokenService>(),
        gh<_i607.AuthEventBus>(),
      ),
    );
    gh.lazySingleton<_i713.AppPreferencesStorage>(
      () => _i865.PreferencesStorage(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i739.LocalizationService>(
      () => _i739.LocalizationService(gh<_i713.AppPreferencesStorage>()),
    );
    gh.lazySingleton<_i605.ThemeService>(
      () => _i605.ThemeService(gh<_i713.AppPreferencesStorage>()),
    );
    gh.lazySingleton<_i228.LicenseRepository>(
      () => _i355.LicenseRepositoryImpl(gh<_i289.SecureDataStorage>()),
    );
    gh.factory<_i356.AppSettingsCubit>(
      () => _i356.AppSettingsCubit(
        gh<_i739.LocalizationService>(),
        gh<_i605.ThemeService>(),
      ),
    );
    gh.factory<_i911.AccessCubit>(
      () => _i911.AccessCubit(gh<_i228.LicenseRepository>()),
    );
    gh.factory<_i188.CustomersCubit>(
      () => _i188.CustomersCubit(gh<_i228.LicenseRepository>()),
    );
    gh.factory<_i217.IssueCubit>(
      () => _i217.IssueCubit(gh<_i228.LicenseRepository>()),
    );
    gh.factory<_i382.ResetCubit>(
      () => _i382.ResetCubit(gh<_i228.LicenseRepository>()),
    );
    gh.factory<_i727.SplashCubit>(
      () => _i727.SplashCubit(gh<_i228.LicenseRepository>()),
    );
    gh.lazySingleton<_i375.AuthInterceptor>(
      () => _i375.AuthInterceptor(
        gh<_i289.SecureDataStorage>(),
        gh<_i739.LocalizationService>(),
      ),
    );
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.dio(
        gh<_i375.AuthInterceptor>(),
        gh<_i130.ErrorInterceptor>(),
        gh<_i349.AppDioLoggingInterceptor>(),
      ),
    );
    return this;
  }
}

class _$NetworkModule extends _i45.NetworkModule {}

class _$StorageModule extends _i907.StorageModule {}
