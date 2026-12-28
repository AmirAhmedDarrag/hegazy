import 'package:injectable/injectable.dart';

import '../../core/base/base_cubit.dart';
import '../../core/base/base_state.dart';
import '../licenses/domain/license_repository.dart';

/// Splash: [IdleState] → [LoadingState] for [splashDuration], then emits [LoadedState].
/// Navigation stays in [SplashScreen] (use [hasKey] in a [BlocListener]).
@injectable
class SplashCubit extends BaseCubit<BaseState> {
  SplashCubit(this._repository) : super(const IdleState());

  final LicenseRepository _repository;

  bool _hasKey = false;

  /// Whether the app was set up, once [runSplash] emits [LoadedState].
  bool get hasKey => _hasKey;

  /// Visible splash wait (no heavy “load”; token read happens after).
  static const Duration splashDuration = Duration(seconds: 1);

  /// Event Handlers ###########################################################
  Future<void> runSplash() async {
    emit(const LoadingState());
    await Future<void>.delayed(splashDuration);

    if (isClosed) return;
    final result = await runRequest(request: _repository.hasKey);
    if (isClosed) return;
    result.fold((_) {}, (hasKey) {
      _hasKey = hasKey;
      emit(const LoadedState());
    });
  }
}
