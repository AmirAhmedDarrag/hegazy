import '../models/api_response.dart';

/// Base for all app-level exceptions (network, server, etc.).
abstract class AppException implements Exception {
  const AppException();
}

/// Thrown when the API returns success: false or a non-2xx with a body we parsed.
class ServerException extends AppException {
  final ApiResponse<dynamic> response;
  ServerException(this.response) : super();
}

/// Thrown for connection/timeout/cancel (no response or network-level failure).
class NetworkException extends AppException {
  final String messageKey;
  const NetworkException(this.messageKey);
}
