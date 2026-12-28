import 'package:app_chucker/app_chucker.dart';

import 'package:app_dio_logger/app_dio_logger.dart';
import 'package:fonkhana_license/core/network/interceptors/error_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../config/env_config.dart';
import '../network/interceptors/auth_interceptor.dart';

/// Provides main [Dio], [refreshDio] (no [ErrorInterceptor]), and dev interceptors.
///
/// [app_chucker] must be [AppChucker.install]’d in [main] before first [Dio] use.
@module
abstract class NetworkModule {
  @lazySingleton
  Dio dio(
    AuthInterceptor authInterceptor,
    ErrorInterceptor errorInterceptor,
    AppDioLoggingInterceptor appDioLoggingInterceptor,
  ) {
    final dio = Dio(
      BaseOptions(
        baseUrl: EnvConfig.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
      ),
    );
    dio.interceptors.add(authInterceptor);
    // Capture traffic before [ErrorInterceptor] retries / resolves.

    if (EnvConfig.isDev && EnvConfig.enableChucker) {
      final chuck = AppChucker.instance.dioInterceptor;
      if (chuck != null) {
        dio.interceptors.add(chuck);
      }
    }

    dio.interceptors.add(errorInterceptor);
    if (EnvConfig.isDev) {
      dio.interceptors.add(appDioLoggingInterceptor);
    }
    return dio;
  }

  /// Dio used only for refresh — no [ErrorInterceptor], so no 401 loop.
  @lazySingleton
  @Named('refreshDio')
  Dio refreshDio() {
    return Dio(
      BaseOptions(
        baseUrl: EnvConfig.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        headers: {
          Headers.contentTypeHeader: Headers.jsonContentType,
          Headers.acceptHeader: Headers.jsonContentType,
        },
      ),
    );
  }

  @lazySingleton
  AppDioLoggingInterceptor appDioLoggingInterceptor() {
    return AppDioLoggingInterceptor(
      innerWidth: 72,
      logRequestHeaders: true,
      logResponseHeaders: true,
    );
  }
}
