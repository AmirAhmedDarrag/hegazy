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
import 'package:fonkhana_data/fonkhana_data.dart' as _i0;
import 'package:fonkhana_owner/core/auth/auth_event_bus.dart' as _i264;
import 'package:fonkhana_owner/core/auth/authentication_service.dart' as _i963;
import 'package:fonkhana_owner/core/di/network_module.dart' as _i83;
import 'package:fonkhana_owner/core/di/storage_module.dart' as _i87;
import 'package:fonkhana_owner/core/localization/localization_service.dart'
    as _i183;
import 'package:fonkhana_owner/core/network/interceptors/auth_interceptor.dart'
    as _i845;
import 'package:fonkhana_owner/core/network/interceptors/error_interceptor.dart'
    as _i384;
import 'package:fonkhana_owner/core/network/refresh_token_service.dart'
    as _i244;
import 'package:fonkhana_owner/core/overlays/overlay_manager.dart' as _i305;
import 'package:fonkhana_owner/core/overlays/toast_manager.dart' as _i815;
import 'package:fonkhana_owner/core/settings/app_settings_cubit.dart' as _i717;
import 'package:fonkhana_owner/core/storage/app_preferences_storage.dart'
    as _i285;
import 'package:fonkhana_owner/core/storage/preferences_storage.dart' as _i580;
import 'package:fonkhana_owner/core/storage/secure_data_storage.dart' as _i258;
import 'package:fonkhana_owner/core/storage/secure_storage.dart' as _i1001;
import 'package:fonkhana_owner/core/theme/theme_service.dart' as _i409;
import 'package:fonkhana_owner/features/credit/presentation/cubits/credit_cubit.dart'
    as _i373;
import 'package:fonkhana_owner/features/credit/presentation/cubits/customer_cubit.dart'
    as _i1027;
import 'package:fonkhana_owner/features/days/presentation/cubits/closed_day_cubit.dart'
    as _i747;
import 'package:fonkhana_owner/features/days/presentation/cubits/closing_cubit.dart'
    as _i230;
import 'package:fonkhana_owner/features/days/presentation/cubits/movements_cubit.dart'
    as _i775;
import 'package:fonkhana_owner/features/days/presentation/cubits/reports_cubit.dart'
    as _i440;
import 'package:fonkhana_owner/features/home/presentation/cubits/home_cubit.dart'
    as _i306;
import 'package:fonkhana_owner/features/lock/data/lock_repository_impl.dart'
    as _i830;
import 'package:fonkhana_owner/features/lock/domain/lock_repository.dart'
    as _i647;
import 'package:fonkhana_owner/features/lock/presentation/cubits/lock_cubit.dart'
    as _i728;
import 'package:fonkhana_owner/features/money/domain/money_group.dart' as _i484;
import 'package:fonkhana_owner/features/money/presentation/cubits/account_cubit.dart'
    as _i217;
import 'package:fonkhana_owner/features/money/presentation/cubits/accounts_cubit.dart'
    as _i378;
import 'package:fonkhana_owner/features/products/domain/product_ref.dart'
    as _i946;
import 'package:fonkhana_owner/features/products/presentation/cubits/product_cubit.dart'
    as _i832;
import 'package:fonkhana_owner/features/products/presentation/cubits/products_cubit.dart'
    as _i368;
import 'package:fonkhana_owner/features/repairs/domain/repair_ref.dart'
    as _i743;
import 'package:fonkhana_owner/features/repairs/presentation/cubits/repair_cubit.dart'
    as _i772;
import 'package:fonkhana_owner/features/repairs/presentation/cubits/repairs_cubit.dart'
    as _i795;
import 'package:fonkhana_owner/features/sales/presentation/cubits/sale_cubit.dart'
    as _i684;
import 'package:fonkhana_owner/features/sales/presentation/cubits/sales_cubit.dart'
    as _i1010;
import 'package:fonkhana_owner/features/session/presentation/cubits/entry_cubit.dart'
    as _i773;
import 'package:fonkhana_owner/features/session/presentation/cubits/session_cubit.dart'
    as _i9;
import 'package:fonkhana_owner/features/shop/data/shop_repository_impl.dart'
    as _i93;
import 'package:fonkhana_owner/features/shop/domain/shop_repository.dart'
    as _i126;
import 'package:fonkhana_owner/features/splash/splash_cubit.dart' as _i404;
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
    gh.lazySingleton<_i126.ShopRepository>(
      () => _i93.ShopRepositoryImpl(gh<_i258.SecureDataStorage>()),
      dispose: (i) => i.close(),
    );
    gh.factoryParam<_i684.SaleCubit, _i0.Sale, dynamic>(
      (sale, _) => _i684.SaleCubit(gh<_i126.ShopRepository>(), sale),
    );
    gh.factoryParam<_i378.AccountsCubit, _i484.MoneyGroup, dynamic>(
      (_group, _) => _i378.AccountsCubit(gh<_i126.ShopRepository>(), _group),
    );
    gh.lazySingleton<_i647.LockRepository>(
      () => _i830.LockRepositoryImpl(gh<_i258.SecureDataStorage>()),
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
    gh.factory<_i773.EntryCubit>(
      () => _i773.EntryCubit(gh<_i126.ShopRepository>()),
    );
    gh.factory<_i9.SessionCubit>(
      () => _i9.SessionCubit(gh<_i126.ShopRepository>()),
    );
    gh.factory<_i404.SplashCubit>(
      () => _i404.SplashCubit(gh<_i126.ShopRepository>()),
    );
    gh.factoryParam<_i1027.CustomerCubit, _i0.CustomerDebt, dynamic>(
      (_opened, _) => _i1027.CustomerCubit(gh<_i126.ShopRepository>(), _opened),
    );
    gh.factory<_i373.CreditCubit>(
      () => _i373.CreditCubit(gh<_i126.ShopRepository>()),
    );
    gh.factory<_i230.ClosingCubit>(
      () => _i230.ClosingCubit(gh<_i126.ShopRepository>()),
    );
    gh.factory<_i775.MovementsCubit>(
      () => _i775.MovementsCubit(gh<_i126.ShopRepository>()),
    );
    gh.factory<_i440.ReportsCubit>(
      () => _i440.ReportsCubit(gh<_i126.ShopRepository>()),
    );
    gh.factory<_i306.HomeCubit>(
      () => _i306.HomeCubit(gh<_i126.ShopRepository>()),
    );
    gh.factory<_i368.ProductsCubit>(
      () => _i368.ProductsCubit(gh<_i126.ShopRepository>()),
    );
    gh.factory<_i795.RepairsCubit>(
      () => _i795.RepairsCubit(gh<_i126.ShopRepository>()),
    );
    gh.factory<_i1010.SalesCubit>(
      () => _i1010.SalesCubit(gh<_i126.ShopRepository>()),
    );
    gh.factoryParam<_i772.RepairCubit, _i743.RepairRef, dynamic>(
      (_ref, _) => _i772.RepairCubit(gh<_i126.ShopRepository>(), _ref),
    );
    gh.factoryParam<_i217.AccountCubit, _i484.AccountRef, dynamic>(
      (_ref, _) => _i217.AccountCubit(gh<_i126.ShopRepository>(), _ref),
    );
    gh.factoryParam<_i747.ClosedDayCubit, _i0.ClosedDay, dynamic>(
      (day, _) => _i747.ClosedDayCubit(gh<_i126.ShopRepository>(), day),
    );
    gh.factoryParam<_i832.ProductCubit, _i946.ProductRef, dynamic>(
      (_ref, _) => _i832.ProductCubit(gh<_i126.ShopRepository>(), _ref),
    );
    gh.lazySingleton<_i845.AuthInterceptor>(
      () => _i845.AuthInterceptor(
        gh<_i258.SecureDataStorage>(),
        gh<_i183.LocalizationService>(),
      ),
    );
    gh.factory<_i728.LockCubit>(
      () => _i728.LockCubit(
        gh<_i647.LockRepository>(),
        gh<_i126.ShopRepository>(),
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
