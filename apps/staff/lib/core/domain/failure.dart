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

/// The shop's computer refused, or was not reached. [error] says why.
class ShopFailure extends Failure {
  const ShopFailure(this.error);
  final Object error;
}

class UnknownFailure extends Failure {
  const UnknownFailure(this.message);
  final String message;
}
