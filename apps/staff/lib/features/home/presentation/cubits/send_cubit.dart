import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/domain/failure.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';

/// Makes sure that all this user recorded today is on the computer.
@injectable
class SendCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  SendCubit(super.shop) {
    changed();
  }

  /// What the computer answered last; null before it was asked.
  Received? received;
  Failure? failure;

  /// APIs & Requests ###########################################################
  Future<void> send() async {
    if (isBusy) return;
    isBusy = true;
    received = null;
    failure = null;
    changed();
    // One that was lost without a word is noticed first. What waited for an
    // answer is settled with the computer before anything else is asked.
    await shop.wake();
    final result = await runRequest(
      request: () => shop.run((s) => s.received()),
      showError: false,
    );
    result.fold((f) => failure = f, (now) => received = now);
    isBusy = false;
    changed();
  }
}
