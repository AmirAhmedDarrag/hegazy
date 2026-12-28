import 'package:fonkhana_license/core/domain/failure.dart';

/// Base for all screen states; features extend this so [BaseScreen] can show toast on error.
abstract class BaseState {
  const BaseState();
}

final class IdleState extends BaseState {
  const IdleState();
}

final class LoadingState extends BaseState {
  const LoadingState();
}

/// Generic “ready after load” state (e.g. splash finished; UI may navigate in a listener).
final class LoadedState extends BaseState {
  const LoadedState();
}

final class EmptyState extends BaseState {
  const EmptyState();
}

final class ErrorState extends BaseState {
  final Failure failure;
  const ErrorState({required this.failure});
}

final class SuccessState<T> extends BaseState {
  final T data;
  const SuccessState(this.data);
}
