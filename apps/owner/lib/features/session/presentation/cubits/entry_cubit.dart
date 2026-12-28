import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/base/base_cubit.dart';
import '../../../../core/base/base_state.dart';
import '../../../shop/domain/shop_repository.dart';

/// Pairing with the shop, and leaving it again. Where the app goes next follows
/// from the connection, not from here.
@injectable
class EntryCubit extends BaseCubit<BaseState> {
  /// Constructor & Data ########################################################
  EntryCubit(this._shop) : super(const IdleState());

  final ShopRepository _shop;
  final code = TextEditingController();

  @override
  Future<void> close() {
    code.dispose();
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

  Future<void> forget() => _run(() => runRequest(request: _shop.forget));

  /// Looks for the computer and for a copy again.
  Future<void> retry() => _run(() async {
    await _shop.wake();
    await _shop.refresh();
  });
}
