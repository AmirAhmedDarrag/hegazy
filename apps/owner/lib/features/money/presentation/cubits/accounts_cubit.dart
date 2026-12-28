import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../shop/presentation/cubits/shop_cubit.dart';
import '../../domain/money_group.dart';

/// The accounts of one group, with what each holds.
@injectable
class AccountsCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  AccountsCubit(super.shop, @factoryParam this._group) {
    follow('accounts', (s) => s.watchAccounts(), (all) => _accounts = all);
    follow('balances', (s) => s.watchBalances(), (all) => _balances = all);
  }

  final MoneyGroup _group;
  List<Account> _accounts = const [];
  Map<String, int> _balances = const {};

  /// A closed account stays in sight while it holds money.
  List<({Account account, int balance})> get shown => [
    for (final a in _accounts)
      if (_balances[a.id] case final balance?
          when _group.kinds.contains(a.kind) && (a.active || balance != 0))
        // An agent's balance is below zero while the shop owes them; people
        // read it as what is left for the agent.
        (account: a, balance: a.kind == AccountKind.agent ? -balance : balance),
  ]..sort((a, b) => a.account.kind.index.compareTo(b.account.kind.index));
}
