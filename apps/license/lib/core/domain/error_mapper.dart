import '../network/constants/network_error_keys.dart';
import '../network/exceptions/app_exceptions.dart';
import 'failure.dart';

/// Maps [Exception] to [Failure]. Used by [BaseRepository.execute].
class ErrorMapper {
  static Failure map(Object e) {
    if (e is LocalException) return LocalFailure(e.problem);
    if (e is ServerException) {
      final code = e.response.statusCode;
      if (code == 404) {
        return const NotFoundFailure();
      }
      return ServerFailure(e.response);
    }
    if (e is NetworkException) {
      if (e.messageKey == NetworkErrorKeys.notFound) {
        return const NotFoundFailure();
      }
      return NetworkFailure(e.messageKey);
    }
    return UnknownFailure(e is Exception ? e.toString() : 'unexpected Error');
  }
}
