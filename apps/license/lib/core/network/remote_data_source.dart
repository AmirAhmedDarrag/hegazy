import 'package:dio/dio.dart';
import 'constants/network_error_keys.dart';
import 'exceptions/app_exceptions.dart';
import 'models/api_response.dart';

/// Base for all remote data sources. Provides [safeApiCall] /
/// [safeApiCallFunction] to parse response and throw [ServerException] /
/// [NetworkException].
///
/// Flow: Dio → Interceptors (network only) → safeApiCall (parse + throw).
abstract class RemoteDataSource {
  final Dio dio;
  RemoteDataSource(this.dio);

  Future<T> safeApiCall<T>({
    required Future<Response<dynamic>> Function() apiCall,
    required T Function(dynamic json) mapper,
  }) async {
    try {
      final response = await apiCall();
      final data = response.data;
      final map = data is Map<String, dynamic>
          ? data
          : (data is Map ? Map<String, dynamic>.from(data) : null);
      if (map == null) {
        throw const NetworkException(NetworkErrorKeys.invalidResponseFormat);
      }
      final apiResponse = ApiResponse<T>.fromJson(
        json: map,
        statusCode: response.statusCode,
        mapper: mapper,
      );
      if (response.statusCode == 404) {
        throw const NetworkException(NetworkErrorKeys.notFound);
      }
      if (!apiResponse.isSuccess) {
        throw ServerException(apiResponse);
      }
      return apiResponse.data as T;
    } on DioException catch (e) {
      final err = e.error;
      if (err is AppException) {
        throw err;
      }
      if (e.response != null) {
        final data = e.response!.data;
        final map = data is Map<String, dynamic>
            ? data
            : (data is Map ? Map<String, dynamic>.from(data) : null);
        if (map != null) {
          try {
            final apiResponse = ApiResponse<dynamic>.fromJson(
              json: map,
              statusCode: e.response?.statusCode,
            );
            throw ServerException(apiResponse);
          } catch (_) {}
        }
      }
      throw const NetworkException(NetworkErrorKeys.unexpectedNetworkError);
    }
  }
}
