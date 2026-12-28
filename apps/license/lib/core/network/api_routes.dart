/// API path constants. Base URL is set in [EnvConfig.baseUrl].
abstract class ApiRoutes {
  ApiRoutes._();
  static const String beforeToken = '/users/before-token';
  static const String refreshToken = '/auth/refresh';
}
