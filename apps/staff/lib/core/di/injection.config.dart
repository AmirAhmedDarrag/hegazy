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
import 'package:fonkhana_staff/core/auth/auth_event_bus.dart' as _i334;
import 'package:fonkhana_staff/core/auth/authentication_service.dart' as _i1055;
import 'package:fonkhana_staff/core/di/network_module.dart' as _i663;
import 'package:fonkhana_staff/core/di/storage_module.dart' as _i394;
import 'package:fonkhana_staff/core/localization/localization_service.dart'
    as _i529;
import 'package:fonkhana_staff/core/network/interceptors/auth_interceptor.dart'
    as _i399;
import 'package:fonkhana_staff/core/network/interceptors/error_interceptor.dart'
    as _i872;
import 'package:fonkhana_staff/core/network/refresh_token_service.dart'
    as _i273;
import 'package:fonkhana_staff/core/overlays/overlay_manager.dart' as _i970;
import 'package:fonkhana_staff/core/overlays/toast_manager.dart' as _i260;
import 'package:fonkhana_staff/core/settings/app_settings_cubit.dart' as _i315;
import 'package:fonkhana_staff/core/storage/app_preferences_storage.dart'
    as _i355;
import 'package:fonkhana_staff/core/storage/preferences_storage.dart' as _i295;
import 'package:fonkhana_staff/core/storage/secure_data_storage.dart' as _i123;
import 'package:fonkhana_staff/core/storage/secure_storage.dart' as _i356;
import 'package:fonkhana_staff/core/theme/theme_service.dart' as _i824;
import 'package:fonkhana_staff/features/credit/presentation/cubits/credit_cubit.dart'
    as _i671;
import 'package:fonkhana_staff/features/credit/presentation/cubits/customer_cubit.dart'
    as _i1002;
import 'package:fonkhana_staff/features/days/presentation/cubits/closed_day_cubit.dart'
    as _i383;
import 'package:fonkhana_staff/features/days/presentation/cubits/closing_cubit.dart'
    as _i351;
import 'package:fonkhana_staff/features/days/presentation/cubits/movements_cubit.dart'
    as _i1005;
import 'package:fonkhana_staff/features/days/presentation/cubits/reports_cubit.dart'
    as _i842;
import 'package:fonkhana_staff/features/money/domain/money_group.dart' as _i395;
import 'package:fonkhana_staff/features/money/presentation/cubits/account_cubit.dart'
    as _i542;
import 'package:fonkhana_staff/features/money/presentation/cubits/accounts_cubit.dart'
    as _i661;
import 'package:fonkhana_staff/features/products/domain/product_form.dart'
    as _i165;
import 'package:fonkhana_staff/features/products/presentation/cubits/product_cubit.dart'
    as _i829;
import 'package:fonkhana_staff/features/products/presentation/cubits/product_form_cubit.dart'
    as _i675;
import 'package:fonkhana_staff/features/products/presentation/cubits/products_cubit.dart'
    as _i46;
import 'package:fonkhana_staff/features/repairs/domain/repair_form.dart'
    as _i536;
import 'package:fonkhana_staff/features/repairs/presentation/cubits/repair_cubit.dart'
    as _i1067;
import 'package:fonkhana_staff/features/repairs/presentation/cubits/repair_form_cubit.dart'
    as _i149;
import 'package:fonkhana_staff/features/repairs/presentation/cubits/repairs_cubit.dart'
    as _i640;
import 'package:fonkhana_staff/features/sales/presentation/cubits/sale_cubit.dart'
    as _i338;
import 'package:fonkhana_staff/features/sales/presentation/cubits/sales_cubit.dart'
    as _i403;
import 'package:fonkhana_staff/features/sales/presentation/cubits/sell_cubit.dart'
    as _i1011;
import 'package:fonkhana_staff/features/session/presentation/cubits/entry_cubit.dart'
    as _i891;
import 'package:fonkhana_staff/features/session/presentation/cubits/session_cubit.dart'
    as _i654;
import 'package:fonkhana_staff/features/shop/data/shop_repository_impl.dart'
    as _i755;
import 'package:fonkhana_staff/features/shop/domain/shop_repository.dart'
    as _i492;
import 'package:fonkhana_staff/features/splash/splash_cubit.dart' as _i849;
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
    gh.lazySingleton<_i492.ShopRepository>(
      () => _i755.ShopRepositoryImpl(gh<_i123.SecureDataStorage>()),
      dispose: (i) => i.close(),
    );
    gh.lazySingleton<_i1055.AuthenticationService>(
      () => _i1055.AuthenticationServiceImpl(gh<_i123.SecureDataStorage>()),
    );
    gh.factoryParam<_i542.AccountCubit, _i395.AccountRef, dynamic>(
      (_ref, _) => _i542.AccountCubit(gh<_i492.ShopRepository>(), _ref),
    );
    gh.factoryParam<_i661.AccountsCubit, _i395.MoneyGroup, dynamic>(
      (_group, _) => _i661.AccountsCubit(gh<_i492.ShopRepository>(), _group),
    );
    gh.factory<_i671.CreditCubit>(
      () => _i671.CreditCubit(gh<_i492.ShopRepository>()),
    );
    gh.factory<_i351.ClosingCubit>(
      () => _i351.ClosingCubit(gh<_i492.ShopRepository>()),
    );
    gh.factory<_i1005.MovementsCubit>(
      () => _i1005.MovementsCubit(gh<_i492.ShopRepository>()),
    );
    gh.factory<_i842.ReportsCubit>(
      () => _i842.ReportsCubit(gh<_i492.ShopRepository>()),
    );
    gh.factory<_i46.ProductsCubit>(
      () => _i46.ProductsCubit(gh<_i492.ShopRepository>()),
    );
    gh.factory<_i640.RepairsCubit>(
      () => _i640.RepairsCubit(gh<_i492.ShopRepository>()),
    );
    gh.factory<_i403.SalesCubit>(
      () => _i403.SalesCubit(gh<_i492.ShopRepository>()),
    );
    gh.factory<_i1011.SellCubit>(
      () => _i1011.SellCubit(gh<_i492.ShopRepository>()),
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
    gh.factoryParam<_i149.RepairFormCubit, _i536.RepairForm, dynamic>(
      (about, _) => _i149.RepairFormCubit(gh<_i492.ShopRepository>(), about),
    );
    gh.factoryParam<_i338.SaleCubit, _i0.Sale, dynamic>(
      (sale, _) => _i338.SaleCubit(gh<_i492.ShopRepository>(), sale),
    );
    gh.factoryParam<_i675.ProductFormCubit, _i165.ProductForm, dynamic>(
      (about, _) => _i675.ProductFormCubit(gh<_i492.ShopRepository>(), about),
    );
    gh.factoryParam<_i1002.CustomerCubit, _i0.CustomerDebt, dynamic>(
      (_opened, _) => _i1002.CustomerCubit(gh<_i492.ShopRepository>(), _opened),
    );
    gh.factory<_i891.EntryCubit>(
      () => _i891.EntryCubit(gh<_i492.ShopRepository>()),
    );
    gh.factory<_i654.SessionCubit>(
      () => _i654.SessionCubit(gh<_i492.ShopRepository>()),
    );
    gh.factory<_i849.SplashCubit>(
      () => _i849.SplashCubit(gh<_i492.ShopRepository>()),
    );
    gh.lazySingleton<_i872.ErrorInterceptor>(
      () => _i872.ErrorInterceptor(
        gh<_i273.RefreshTokenService>(),
        gh<_i334.AuthEventBus>(),
      ),
    );
    gh.factoryParam<_i1067.RepairCubit, _i536.RepairRef, dynamic>(
      (_ref, _) => _i1067.RepairCubit(gh<_i492.ShopRepository>(), _ref),
    );
    gh.factoryParam<_i383.ClosedDayCubit, _i0.ClosedDay, dynamic>(
      (day, _) => _i383.ClosedDayCubit(gh<_i492.ShopRepository>(), day),
    );
    gh.factoryParam<_i829.ProductCubit, _i165.ProductRef, dynamic>(
      (_ref, _) => _i829.ProductCubit(gh<_i492.ShopRepository>(), _ref),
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
