import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../shop/presentation/cubits/shop_cubit.dart';

/// Everyone who owes the shop.
@injectable
class CreditCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  CreditCubit(super.shop) {
    follow('customers', (s) => s.watchCustomers(), (all) => _all = all);
  }

  List<CustomerDebt> _all = const [];
  late final search = field();

  int get owed => _all.fold(0, (sum, c) => sum + c.owed);

  /// Those who owe, or everyone who matches a search.
  List<CustomerDebt> get shown {
    final text = search.text.trim();
    return [
      for (final c in _all)
        if (text.isEmpty ? c.owed != 0 : _holds(c, text)) c,
    ];
  }

  static bool _holds(CustomerDebt c, String text) =>
      c.name.contains(text) || (c.phone ?? '').contains(text);
}
