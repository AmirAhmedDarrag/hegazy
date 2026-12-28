import '../network/models/api_response.dart';

/// Domain-level failure (for UI / Cubit). Repositories map [AppException] → [Failure].
abstract class Failure {
  const Failure();
}

class ServerFailure extends Failure {
  ServerFailure(this.response) : super();
  final ApiResponse<dynamic> response;
}

class NetworkFailure extends Failure {
  const NetworkFailure(this.messageKey);
  final String messageKey;
}

class NotFoundFailure extends Failure {
  const NotFoundFailure();
}

/// Something wrong with what was entered here, not with a server.
enum LocalProblem {
  badResetRequest,
  wrongPassword,
  badKeyFile,
  keyExists,
  badDeviceCode,
  badEnd,
  locked,
}

class LocalException implements Exception {
  const LocalException(this.problem);
  final LocalProblem problem;
}

class LocalFailure extends Failure {
  const LocalFailure(this.problem);
  final LocalProblem problem;
}

class UnknownFailure extends Failure {
  const UnknownFailure(this.message);
  final String message;
}
