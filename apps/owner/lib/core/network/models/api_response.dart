/// Generic API response wrapper: success flag, message, and optional data.
///
/// Use with [RemoteDataSource.safeApiCall] and a [mapper] for [data].
///
/// ```dart
/// final apiResponse = ApiResponse<UserModel>.fromJson(
///   response.data,
///   (json) => UserModel.fromJson(json as Map<String, dynamic>),
/// );
/// ```
class ApiResponse<T> {
  const ApiResponse({this.statusCode, this.message, this.code, this.data});

  final int? statusCode;
  final String? message;
  final String? code;
  final T? data;

  factory ApiResponse.fromJson({
    required Map<String, dynamic> json,
    required int? statusCode,
    T Function(dynamic)? mapper,
  }) {
    final rawData = json['data'];
    final m = mapper;
    final T? parsed = m == null
        ? null
        : (rawData != null ? m(rawData) : m(json));
    return ApiResponse<T>(
      statusCode: statusCode ?? (json['statusCode'] as num?)?.toInt(),
      message: json['message'] as String?,
      code: json['code'] as String?,
      data: parsed,
    );
  }

  bool get isSuccess => (statusCode ?? 0) >= 200 && (statusCode ?? 0) < 300;
}
