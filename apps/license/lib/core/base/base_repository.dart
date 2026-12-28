import 'package:dartz/dartz.dart';

import '../domain/error_mapper.dart';
import '../domain/failure.dart';
import '../network/exceptions/app_exceptions.dart';

/// Base for repositories. [execute] runs an action and converts exceptions to [Left(Failure)].
///
/// Usage:
/// ```dart
/// class AuthRepositoryImpl extends BaseRepository implements AuthRepository {
///   AuthRepositoryImpl(this._remote);
///   final AuthRemoteDataSource _remote;
///
///   @override
///   Future<Either<Failure, User>> login(String email, String pass) {
///     return execute(() async {
///       final model = await _remote.login(email, pass);
///       return model.toEntity();
///     });
///   }
/// }
/// ```
abstract class BaseRepository {
  Future<Either<Failure, T>> execute<T>(Future<T> Function() action) async {
    try {
      final result = await action();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ErrorMapper.map(e));
    } on NetworkException catch (e) {
      return Left(ErrorMapper.map(e));
    } catch (e) {
      return Left(ErrorMapper.map(e));
    }
  }
}
