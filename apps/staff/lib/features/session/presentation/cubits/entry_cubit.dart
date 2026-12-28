import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/base/base_cubit.dart';
import '../../../../core/base/base_state.dart';
import '../../../shop/domain/shop_repository.dart';

/// Pairing, signing in, and leaving again. Where the app goes next follows from
/// the connection, not from here.
@injectable
class EntryCubit extends BaseCubit<BaseState> {
  /// Constructor & Data ########################################################
  EntryCubit(this._shop) : super(const IdleState());

  final ShopRepository _shop;
  final code = TextEditingController();
  final username = TextEditingController();
  final password = TextEditingController();

  @override
  Future<void> close() {
    code.dispose();
    username.dispose();
    password.dispose();
    return super.close();
  }

  /// Runs [request] unless one is running, or the screen is gone meanwhile.
  Future<void> _run(Future<void> Function() request) async {
    if (state is LoadingState) return;
    emit(const LoadingState());
    await request();
    if (!isClosed && state is LoadingState) emit(const IdleState());
  }

  @override
  void emit(BaseState state) {
    if (!isClosed) super.emit(state);
  }

  /// APIs & Requests ###########################################################
  Future<void> pair(String text, {required String phoneName}) => _run(
    () => runRequest(request: () => _shop.pair(text, phoneName: phoneName)),
  );

  Future<void> signIn() => _run(
    () => runRequest(
      request: () => _shop.signIn(username.text.trim(), password.text),
    ),
  );

  Future<void> signOut() => _run(() => runRequest(request: _shop.signOut));

  Future<void> forget() => _run(() => runRequest(request: _shop.forget));
}
