import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../shop/presentation/cubits/shop_cubit.dart';
import '../../domain/money_group.dart';

/// One account, and its newest operations.
@injectable
class AccountCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  AccountCubit(super.shop, @factoryParam this._ref) {
    follow('accounts', (s) => s.watchAccounts(), (all) => _accounts = all);
    follow('balances', (s) => s.watchBalances(), (all) => _balances = all);
    follow('latest', (s) => s.watchLatest(_ref.id), (all) => latest = all);
  }

  final AccountRef _ref;
  List<Account> _accounts = const [];
  Map<String, int> _balances = const {};
  List<RecordedOperation> latest = const [];

  Account? get account => _accounts.where((a) => a.id == _ref.id).firstOrNull;
  int get balance => _balances[_ref.id] ?? 0;
}
