import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../shop/presentation/cubits/shop_cubit.dart';

/// Where the shop's money is, and what the open day earned.
@injectable
class HomeCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  HomeCubit(super.shop) {
    follow('accounts', (s) => s.watchAccounts(), (all) => _accounts = all);
    follow('balances', (s) => s.watchBalances(), (all) => _balances = all);
    follow('report', (s) => s.watchReport(), (now) => today = now);
  }

  List<Account> _accounts = const [];
  Map<String, int> _balances = const {};
  late ShopReport today;

  int get drawer => _balances[FonkhanaDatabase.drawerId] ?? 0;
  int get credit => _balances[FonkhanaDatabase.creditId] ?? 0;

  /// What all the accounts of [kind] hold; null when the shop has none.
  int? sumOf(AccountKind kind) {
    final all = _accounts.where((a) => a.kind == kind);
    return all.isEmpty
        ? null
        : all.fold<int>(0, (sum, a) => sum + (_balances[a.id] ?? 0));
  }

  /// APIs & Requests ###########################################################
  Future<void> unpair() => runRequest(request: shop.forget);
}
