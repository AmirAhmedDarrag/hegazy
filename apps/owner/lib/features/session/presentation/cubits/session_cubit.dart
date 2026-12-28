import 'dart:async';

import 'package:fonkhana_link/fonkhana_link.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/base/base_cubit.dart';
import '../../../../core/base/base_state.dart';
import '../../../shop/domain/shop_repository.dart';

final class SessionState extends BaseState {
  // ignore: prefer_const_constructors_in_immutables
  SessionState(this.watch);
  final WatchState watch;
}

/// Where the shop's records come from now, for the whole app.
@injectable
class SessionCubit extends BaseCubit<SessionState> {
  /// Constructor & Data ########################################################
  SessionCubit(this._shop) : super(SessionState(_shop.state));

  final ShopRepository _shop;
  StreamSubscription<void>? _listening;

  WatchState get watch => _shop.state;

  @override
  Future<void> close() async {
    await _listening?.cancel();
    return super.close();
  }

  /// Event Handlers ############################################################
  /// Goes on from here once the splash screen is done.
  void start() {
    _listening ??= _shop.states.listen((now) => emit(SessionState(now)));
    emit(SessionState(_shop.state));
  }

  /// APIs & Requests ###########################################################
  Future<void> wake() => _shop.wake();
  Future<void> refresh() => _shop.refresh();
}
