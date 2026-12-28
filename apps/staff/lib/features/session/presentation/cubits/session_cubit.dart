import 'dart:async';

import 'package:fonkhana_link/fonkhana_link.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/base/base_cubit.dart';
import '../../../../core/base/base_state.dart';
import '../../../shop/domain/shop_repository.dart';

final class SessionState extends BaseState {
  // ignore: prefer_const_constructors_in_immutables
  SessionState(this.link);
  final LinkState link;
}

/// The computer said what became of an operation whose answer was lost.
final class SettledState extends SessionState {
  SettledState(super.link, this.settled);
  final Settled settled;
}

/// The connection and who is signed in, for the whole app.
@injectable
class SessionCubit extends BaseCubit<SessionState> {
  /// Constructor & Data ########################################################
  SessionCubit(this._shop) : super(SessionState(_shop.state));

  final ShopRepository _shop;
  final _listening = <StreamSubscription<void>>[];

  LinkState get link => _shop.state;

  @override
  Future<void> close() async {
    for (final s in _listening) {
      await s.cancel();
    }
    return super.close();
  }

  /// Event Handlers ############################################################
  /// Goes on from here once the splash screen is done.
  void start() {
    if (_listening.isNotEmpty) return;
    _listening
      ..add(_shop.states.listen((link) => emit(SessionState(link))))
      ..add(
        _shop.settled.listen(
          (settled) => emit(SettledState(_shop.state, settled)),
        ),
      );
    emit(SessionState(_shop.state));
  }

  /// APIs & Requests ###########################################################
  Future<void> wake() => _shop.wake();
}
