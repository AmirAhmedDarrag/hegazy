import 'dart:async';
import 'package:fonkhana_license/core/network/api_routes.dart';
import 'package:fonkhana_license/core/network/models/api_response.dart';
import 'package:fonkhana_license/core/network/models/credentials.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../storage/secure_data_storage.dart';
import 'constants/http_body_keys.dart';

/// Single-flight refresh: one refresh request, all concurrent 401s wait for it.
/// Uses [@Named('refreshDio')] so no ErrorInterceptor → no loop.
@lazySingleton
class RefreshTokenService {
  RefreshTokenService(@Named('refreshDio') this.dio, this.secureStorage);

  final Dio dio;
  final SecureDataStorage secureStorage;

  Completer<String?>? _refreshCompleter;

  /// Returns new access token or null on failure. Concurrent callers share one refresh.
  Future<String?> refreshToken() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<String?>();

    try {
      final refreshToken = await secureStorage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        _refreshCompleter!.complete(null);
        return null;
      }

      final response = await dio.post<dynamic>(
        ApiRoutes.refreshToken,
        data: {HttpBodyKeys.refreshToken: refreshToken},
      );

      if (response.data is Map) {
        final body = Map<String, dynamic>.from(response.data as Map);
        final apiResponse = ApiResponse<Credentials>.fromJson(
          json: body,
          statusCode: response.statusCode,
          mapper: (Object? data) {
            if (data is! Map) {
              throw ArgumentError('refresh token body must be a map');
            }
            return Credentials.fromMap(Map<String, dynamic>.from(data));
          },
        );
        if (apiResponse.isSuccess && apiResponse.data != null) {
          await secureStorage.setAccessToken(apiResponse.data!.accessToken);
          await secureStorage.setRefreshToken(apiResponse.data!.refreshToken);
          _refreshCompleter!.complete(apiResponse.data!.accessToken);
          return apiResponse.data!.accessToken;
        }
      }
      _refreshCompleter!.complete(null);
      return null;
    } catch (e) {
      _refreshCompleter!.completeError(e);
      rethrow;
    } finally {
      _refreshCompleter = null;
    }
  }
}
