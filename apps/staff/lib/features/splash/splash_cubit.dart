import 'package:fonkhana_link/fonkhana_link.dart';
import 'package:injectable/injectable.dart';

import '../../core/base/base_cubit.dart';
import '../../core/base/base_state.dart';
import '../shop/domain/shop_repository.dart';

/// Splash: opens the connection, then emits [LoadedState]. Where the app goes
/// from there follows from the connection.
@injectable
class SplashCubit extends BaseCubit<BaseState> {
  /// Constructor & Data #######################################################
  SplashCubit(this._shop) : super(const IdleState());

  final ShopRepository _shop;

  /// Visible splash wait.
  static const Duration splashDuration = Duration(seconds: 1);

  /// How long the computer may take before its screen says it is looked for.
  static const Duration _patience = Duration(seconds: 3);

  /// Event Handlers ###########################################################
  Future<void> runSplash() async {
    emit(const LoadingState());
    final shown = Future<void>.delayed(splashDuration);
    final reached = _shop.states
        .firstWhere((s) => s.stage != LinkStage.searching)
        .timeout(_patience, onTimeout: () => _shop.state);
    await _shop.open();
    await reached;
    await shown;
    if (!isClosed) emit(const LoadedState());
  }
}
