import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../constants/http_headers_keys.dart';
import '../../localization/localization_service.dart';
import '../../storage/secure_data_storage.dart';

/// Interceptor that attaches auth token and locale headers to every request.
@lazySingleton
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._secureStorage, this._localization);

  final SecureDataStorage _secureStorage;
  final LocalizationService _localization;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    /// Add Headers ###########################################################
    final token = await _secureStorage.getAccessToken();
    if (token?.isNotEmpty ?? false) {
      options.headers.putIfAbsent(
        HttpHeadersKeys.authorization,
        () => '${HttpHeadersKeys.bearer} $token',
      );
    }

    options.headers.putIfAbsent(
      HttpHeadersKeys.acceptLanguage,
      () => _localization.getCurrentLocale().languageCode,
    );
    options.headers.putIfAbsent(
      Headers.contentTypeHeader,
      () => Headers.jsonContentType,
    );
    options.headers.putIfAbsent(
      Headers.acceptHeader,
      () => Headers.jsonContentType,
    );

    handler.next(options);
  }
}
