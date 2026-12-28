import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../shop/presentation/cubits/shop_cubit.dart';

/// What one customer owes, and what they took and paid.
@injectable
class CustomerCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  CustomerCubit(super.shop, @factoryParam this._opened) {
    follow('customers', (s) => s.watchCustomers(), (all) => _all = all);
    follow(
      'latest',
      (s) => s.watchLatest(FonkhanaDatabase.creditId, customer: _opened.id),
      (all) => latest = all,
    );
  }

  final CustomerDebt _opened;
  List<CustomerDebt> _all = const [];
  List<RecordedOperation> latest = const [];

  CustomerDebt get customer =>
      _all.where((c) => c.id == _opened.id).firstOrNull ?? _opened;
}
