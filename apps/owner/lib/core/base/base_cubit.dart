import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/failure.dart';
import 'base_state.dart';

/// Base cubit that every feature cubit should extend.
///
/// Provides:
/// - [runRequest] — runs a repo call, returns [Either]; Cubit emits state (e.g. [ErrorState])
/// - Screen shows toast via [BaseScreen] [BlocListener] (no UI in Cubit)
///
/// Usage:
/// ```dart
/// final either = await runRequest(request: () => _repo.login(email, pw));
/// either?.fold(
///   (f) => emit(ErrorState(failure: f)),
///   (user) => emit(LoginSuccess(user)),
/// );
/// ```
abstract class BaseCubit<S extends BaseState> extends Cubit<S> {
  BaseCubit(super.initialState);

  /// Runs a repository call that returns [Either]<[Failure], T>.
  /// If [showError] is true and result is Left, emits [ErrorState]; [BaseScreen] shows toast.
  /// Caller can still fold and emit success/other states.
  Future<Either<Failure, T>> runRequest<T>({
    required Future<Either<Failure, T>> Function() request,
    bool showError = true,
  }) async {
    final either = await request.call();
    if (showError && either.isLeft()) {
      either.fold((f) => emit(ErrorState(failure: f) as S), (_) {});
    }
    return either;
  }
}
