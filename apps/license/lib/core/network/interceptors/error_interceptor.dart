import 'package:fonkhana_license/core/di/injection.dart';
import 'package:fonkhana_license/core/network/constants/http_headers_keys.dart';
import 'package:fonkhana_license/core/network/constants/http_extras_keys.dart';
import 'package:fonkhana_license/core/network/models/api_response.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../auth/auth_event_bus.dart';
import '../../utils/app_logger.dart';
import '../constants/network_error_keys.dart';
import '../exceptions/app_exceptions.dart';
import '../refresh_token_service.dart';

/// Key in [RequestOptions.extra]: true if we already retried this request after refresh.

/// Interceptor for auth and network errors.
///
/// - 401 with body code [NetworkErrorKeys.accessTokenExpired]: single-flight refresh, then retry via [RefreshTokenService.dio].
/// - 401 otherwise: if request had Authorization → logout; else pass through (e.g. wrong login credentials).
/// - Timeout/cancel/connection → [NetworkErrorKeys.accessTokenExpired] with matching key.
@lazySingleton
class ErrorInterceptor extends Interceptor {
  ErrorInterceptor(this.refreshService, this._authEventBus);

  final RefreshTokenService refreshService;
  final AuthEventBus _authEventBus;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final statusCode = err.response?.statusCode;
    final request = err.requestOptions;

    ///
    /// May needs [token refresh] if code is [NetworkErrorKeys.accessTokenExpired]
    ///
    if (statusCode == 401) {
      final code = _getCodeFromResponse(err.response);

      // Only refresh when backend says access token expired (not wrong credentials etc.)
      if (code == NetworkErrorKeys.accessTokenExpired) {
        if (request.extra[HttpExtrasKeys.retried] == true) {
          AppLogger.w('401 after retry — logout');
          _authEventBus.logout();
          _rejectSessionExpired(handler, err);
          return;
        }

        try {
          final newToken = await refreshService.refreshToken();
          if (newToken == null || newToken.isEmpty) {
            _authEventBus.logout();
            _rejectSessionExpired(handler, err);
            return;
          }

          request.headers.putIfAbsent(
            HttpHeadersKeys.authorization,
            () => '${HttpHeadersKeys.bearer} $newToken',
          );
          request.extra[HttpExtrasKeys.retried] = true;

          final clonedResponse = await getIt<Dio>().fetch<dynamic>(request);
          handler.resolve(clonedResponse);
          return;
        } catch (e, s) {
          AppLogger.e('Refresh token failed', e, s);
          _authEventBus.logout();
          _rejectSessionExpired(handler, err);
          return;
        }
      }

      // Other 401: e.g. wrong credentials on login, or session invalid without ACCESS_TOKEN_EXPIRED
      final hadAuth =
          request.headers.containsKey(HttpHeadersKeys.authorization) &&
          ((request.headers[HttpHeadersKeys.authorization] as String?)
                  ?.isNotEmpty ??
              false);
      if (hadAuth) {
        AppLogger.w('401 with token — logout');
        _authEventBus.logout();
        _rejectSessionExpired(handler, err);
        return;
      }

      handler.next(err);
      return;
    }

    if (statusCode == 404) {
      handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          response: err.response,
          type: err.type,
          error: const NetworkException(NetworkErrorKeys.notFound),
        ),
      );
      return;
    }

    ///
    /// Handle other statuses ###############################################
    ///
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            response: err.response,
            type: err.type,
            error: const NetworkException(NetworkErrorKeys.connectionTimeout),
          ),
        );
        return;
      case DioExceptionType.cancel:
        handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            response: err.response,
            type: err.type,
            error: const NetworkException(NetworkErrorKeys.requestCancelled),
          ),
        );
        return;
      case DioExceptionType.connectionError:
        handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            response: err.response,
            type: err.type,
            error: const NetworkException(NetworkErrorKeys.noInternet),
          ),
        );
        return;
      case DioExceptionType.unknown:
        handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            response: err.response,
            type: err.type,
            error: const NetworkException(NetworkErrorKeys.unknownError),
          ),
        );
        return;
      default:
        AppLogger.e('API Error', err.error, err.stackTrace);
        handler.next(err);
    }
  }

  String? _getCodeFromResponse(Response<dynamic>? response) {
    final data = response?.data;
    if (data is! Map) return null;
    final apiResponse = ApiResponse<dynamic>.fromJson(
      json: Map<String, dynamic>.from(data),
      statusCode: response!.statusCode,
    );
    return apiResponse.code;
  }

  void _rejectSessionExpired(
    ErrorInterceptorHandler handler,
    DioException err,
  ) {
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: const NetworkException(NetworkErrorKeys.sessionExpired),
      ),
    );
  }
}
