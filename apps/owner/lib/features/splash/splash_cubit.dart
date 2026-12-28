import 'package:fonkhana_link/fonkhana_link.dart';
import 'package:injectable/injectable.dart';

import '../../core/base/base_cubit.dart';
import '../../core/base/base_state.dart';
import '../shop/domain/shop_repository.dart';

/// Splash: opens the connection and the copy, then emits [LoadedState]. Where
/// the app goes from there follows from them.
@injectable
class SplashCubit extends BaseCubit<BaseState> {
  /// Constructor & Data #######################################################
  SplashCubit(this._shop) : super(const IdleState());

  final ShopRepository _shop;

  /// Visible splash wait.
  static const Duration splashDuration = Duration(seconds: 1);

  /// How long the computer may take before a screen says it is looked for.
  static const Duration _patience = Duration(seconds: 3);

  /// Event Handlers ###########################################################
  Future<void> runSplash() async {
    emit(const LoadingState());
    final shown = Future<void>.delayed(splashDuration);
    await _shop.open();
    bool isSettled(WatchState s) =>
        s.hasRecords || s.link.stage != LinkStage.searching;
    if (!isSettled(_shop.state)) {
      await _shop.states
          .firstWhere(isSettled)
          .timeout(_patience, onTimeout: () => _shop.state);
    }
    await shown;
    if (!isClosed) emit(const LoadedState());
  }
}
