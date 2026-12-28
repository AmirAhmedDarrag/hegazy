import 'package:injectable/injectable.dart';

import '../../core/base/base_cubit.dart';
import '../../core/base/base_state.dart';

/// Splash: [IdleState] → [LoadingState] for [splashDuration], then emits [LoadedState].
/// Navigation stays in [SplashScreen] (use [isLoggedIn] in a [BlocListener]).
@injectable
class SplashCubit extends BaseCubit<BaseState> {
  SplashCubit() : super(const IdleState());

  bool _isLoggedIn = false;

  /// Session result after [runSplash] completes and emits [LoadedState].
  bool get isLoggedIn => _isLoggedIn;

  /// Visible splash wait (no heavy “load”; token read happens after).
  static const Duration splashDuration = Duration(seconds: 1);

  /// Event Handlers ###########################################################
  Future<void> runSplash() async {
    emit(const LoadingState());
    await Future<void>.delayed(splashDuration);

    if (isClosed) return;

    _isLoggedIn = false;

    emit(const LoadedState());
  }
}
