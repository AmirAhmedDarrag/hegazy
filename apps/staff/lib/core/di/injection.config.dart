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
import 'package:fonkhana_data/fonkhana_data.dart' as _i87;
import 'package:fonkhana_staff/core/auth/auth_event_bus.dart' as _i1017;
import 'package:fonkhana_staff/core/auth/authentication_service.dart' as _i531;
import 'package:fonkhana_staff/core/di/network_module.dart' as _i759;
import 'package:fonkhana_staff/core/di/storage_module.dart' as _i131;
import 'package:fonkhana_staff/core/localization/localization_service.dart'
    as _i117;
import 'package:fonkhana_staff/core/network/interceptors/auth_interceptor.dart'
    as _i669;
import 'package:fonkhana_staff/core/network/interceptors/error_interceptor.dart'
    as _i731;
import 'package:fonkhana_staff/core/network/refresh_token_service.dart' as _i80;
import 'package:fonkhana_staff/core/overlays/overlay_manager.dart' as _i481;
import 'package:fonkhana_staff/core/overlays/toast_manager.dart' as _i699;
import 'package:fonkhana_staff/core/settings/app_settings_cubit.dart' as _i123;
import 'package:fonkhana_staff/core/storage/app_preferences_storage.dart'
    as _i1039;
import 'package:fonkhana_staff/core/storage/preferences_storage.dart' as _i859;
import 'package:fonkhana_staff/core/storage/secure_data_storage.dart' as _i524;
import 'package:fonkhana_staff/core/storage/secure_storage.dart' as _i724;
import 'package:fonkhana_staff/core/theme/theme_service.dart' as _i584;
import 'package:fonkhana_staff/features/credit/presentation/cubits/credit_cubit.dart'
    as _i235;
import 'package:fonkhana_staff/features/credit/presentation/cubits/customer_cubit.dart'
    as _i84;
import 'package:fonkhana_staff/features/days/presentation/cubits/closed_day_cubit.dart'
    as _i57;
import 'package:fonkhana_staff/features/days/presentation/cubits/closing_cubit.dart'
    as _i109;
import 'package:fonkhana_staff/features/days/presentation/cubits/movements_cubit.dart'
    as _i253;
import 'package:fonkhana_staff/features/days/presentation/cubits/reports_cubit.dart'
    as _i192;
import 'package:fonkhana_staff/features/home/presentation/cubits/send_cubit.dart'
    as _i908;
import 'package:fonkhana_staff/features/money/domain/money_group.dart'
    as _i1029;
import 'package:fonkhana_staff/features/money/presentation/cubits/account_cubit.dart'
    as _i189;
import 'package:fonkhana_staff/features/money/presentation/cubits/accounts_cubit.dart'
    as _i960;
import 'package:fonkhana_staff/features/products/domain/product_form.dart'
    as _i366;
import 'package:fonkhana_staff/features/products/presentation/cubits/product_cubit.dart'
    as _i819;
import 'package:fonkhana_staff/features/products/presentation/cubits/product_form_cubit.dart'
    as _i807;
import 'package:fonkhana_staff/features/products/presentation/cubits/products_cubit.dart'
    as _i295;
import 'package:fonkhana_staff/features/repairs/domain/repair_form.dart'
    as _i298;
import 'package:fonkhana_staff/features/repairs/presentation/cubits/repair_cubit.dart'
    as _i324;
import 'package:fonkhana_staff/features/repairs/presentation/cubits/repair_form_cubit.dart'
    as _i486;
import 'package:fonkhana_staff/features/repairs/presentation/cubits/repairs_cubit.dart'
    as _i132;
import 'package:fonkhana_staff/features/sales/presentation/cubits/sale_cubit.dart'
    as _i1030;
import 'package:fonkhana_staff/features/sales/presentation/cubits/sales_cubit.dart'
    as _i941;
import 'package:fonkhana_staff/features/sales/presentation/cubits/sell_cubit.dart'
    as _i647;
import 'package:fonkhana_staff/features/session/presentation/cubits/entry_cubit.dart'
    as _i130;
import 'package:fonkhana_staff/features/session/presentation/cubits/session_cubit.dart'
    as _i231;
import 'package:fonkhana_staff/features/shop/data/shop_repository_impl.dart'
    as _i747;
import 'package:fonkhana_staff/features/shop/domain/shop_repository.dart'
    as _i66;
import 'package:fonkhana_staff/features/splash/splash_cubit.dart' as _i705;
import 'package:get_it/get_it.dart' as _i174;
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
    gh.lazySingleton<_i1017.AuthEventBus>(() => _i1017.AuthEventBus());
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
    gh.lazySingleton<_i481.OverlayManager>(() => _i481.OverlayManager());
    gh.lazySingleton<_i699.ToastManager>(() => _i699.ToastManager());
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.refreshDio(),
      instanceName: 'refreshDio',
    );
    gh.lazySingleton<_i524.SecureDataStorage>(
      () => _i724.SecureStorage(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i1039.AppPreferencesStorage>(
      () => _i859.PreferencesStorage(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i117.LocalizationService>(
      () => _i117.LocalizationService(gh<_i1039.AppPreferencesStorage>()),
    );
    gh.lazySingleton<_i584.ThemeService>(
      () => _i584.ThemeService(gh<_i1039.AppPreferencesStorage>()),
    );
    gh.factory<_i123.AppSettingsCubit>(
      () => _i123.AppSettingsCubit(
        gh<_i117.LocalizationService>(),
        gh<_i584.ThemeService>(),
      ),
    );
    gh.lazySingleton<_i80.RefreshTokenService>(
      () => _i80.RefreshTokenService(
        gh<_i361.Dio>(instanceName: 'refreshDio'),
        gh<_i524.SecureDataStorage>(),
      ),
    );
    gh.lazySingleton<_i531.AuthenticationService>(
      () => _i531.AuthenticationServiceImpl(gh<_i524.SecureDataStorage>()),
    );
    gh.lazySingleton<_i66.ShopRepository>(
      () => _i747.ShopRepositoryImpl(gh<_i524.SecureDataStorage>()),
      dispose: (i) => i.close(),
    );
    gh.factoryParam<_i1030.SaleCubit, _i87.Sale, dynamic>(
      (sale, _) => _i1030.SaleCubit(gh<_i66.ShopRepository>(), sale),
    );
    gh.factoryParam<_i486.RepairFormCubit, _i298.RepairForm, dynamic>(
      (about, _) => _i486.RepairFormCubit(gh<_i66.ShopRepository>(), about),
    );
    gh.factoryParam<_i84.CustomerCubit, _i87.CustomerDebt, dynamic>(
      (_opened, _) => _i84.CustomerCubit(gh<_i66.ShopRepository>(), _opened),
    );
    gh.factoryParam<_i57.ClosedDayCubit, _i87.ClosedDay, dynamic>(
      (day, _) => _i57.ClosedDayCubit(gh<_i66.ShopRepository>(), day),
    );
    gh.lazySingleton<_i669.AuthInterceptor>(
      () => _i669.AuthInterceptor(
        gh<_i524.SecureDataStorage>(),
        gh<_i117.LocalizationService>(),
      ),
    );
    gh.factoryParam<_i960.AccountsCubit, _i1029.MoneyGroup, dynamic>(
      (_group, _) => _i960.AccountsCubit(gh<_i66.ShopRepository>(), _group),
    );
    gh.factoryParam<_i189.AccountCubit, _i1029.AccountRef, dynamic>(
      (_ref, _) => _i189.AccountCubit(gh<_i66.ShopRepository>(), _ref),
    );
    gh.factoryParam<_i324.RepairCubit, _i298.RepairRef, dynamic>(
      (_ref, _) => _i324.RepairCubit(gh<_i66.ShopRepository>(), _ref),
    );
    gh.lazySingleton<_i731.ErrorInterceptor>(
      () => _i731.ErrorInterceptor(
        gh<_i80.RefreshTokenService>(),
        gh<_i1017.AuthEventBus>(),
      ),
    );
    gh.factory<_i235.CreditCubit>(
      () => _i235.CreditCubit(gh<_i66.ShopRepository>()),
    );
    gh.factory<_i109.ClosingCubit>(
      () => _i109.ClosingCubit(gh<_i66.ShopRepository>()),
    );
    gh.factory<_i253.MovementsCubit>(
      () => _i253.MovementsCubit(gh<_i66.ShopRepository>()),
    );
    gh.factory<_i192.ReportsCubit>(
      () => _i192.ReportsCubit(gh<_i66.ShopRepository>()),
    );
    gh.factory<_i908.SendCubit>(
      () => _i908.SendCubit(gh<_i66.ShopRepository>()),
    );
    gh.factory<_i295.ProductsCubit>(
      () => _i295.ProductsCubit(gh<_i66.ShopRepository>()),
    );
    gh.factory<_i132.RepairsCubit>(
      () => _i132.RepairsCubit(gh<_i66.ShopRepository>()),
    );
    gh.factory<_i941.SalesCubit>(
      () => _i941.SalesCubit(gh<_i66.ShopRepository>()),
    );
    gh.factory<_i647.SellCubit>(
      () => _i647.SellCubit(gh<_i66.ShopRepository>()),
    );
    gh.factoryParam<_i807.ProductFormCubit, _i366.ProductForm, dynamic>(
      (about, _) => _i807.ProductFormCubit(gh<_i66.ShopRepository>(), about),
    );
    gh.factory<_i130.EntryCubit>(
      () => _i130.EntryCubit(gh<_i66.ShopRepository>()),
    );
    gh.factory<_i231.SessionCubit>(
      () => _i231.SessionCubit(gh<_i66.ShopRepository>()),
    );
    gh.factory<_i705.SplashCubit>(
      () => _i705.SplashCubit(gh<_i66.ShopRepository>()),
    );
    gh.factoryParam<_i819.ProductCubit, _i366.ProductRef, dynamic>(
      (_ref, _) => _i819.ProductCubit(gh<_i66.ShopRepository>(), _ref),
    );
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.dio(
        gh<_i669.AuthInterceptor>(),
        gh<_i731.ErrorInterceptor>(),
        gh<_i349.AppDioLoggingInterceptor>(),
      ),
    );
    return this;
  }
}

class _$NetworkModule extends _i759.NetworkModule {}

class _$StorageModule extends _i131.StorageModule {}
