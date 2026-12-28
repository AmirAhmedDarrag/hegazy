import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';

/// What one customer owes, and collecting it.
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
  late final amountField = field();
  late final note = field();

  CustomerDebt get customer =>
      _all.where((c) => c.id == _opened.id).firstOrNull ?? _opened;

  /// What is left after collecting the typed amount.
  int? get after => switch (parsePounds(amountField.text)) {
    final amount? when amount <= customer.owed => customer.owed - amount,
    _ => null,
  };

  /// Event Handlers ############################################################
  void clear() {
    amountField.clear();
    note.clear();
  }

  /// APIs & Requests ###########################################################
  Future<void> collect() async {
    final amount = parsePounds(amountField.text);
    if (amount == null || amount == 0) return refuse(l10n.shopAmountMissing);
    final what = l10n.creditCollectOf(customer.name, formatPounds(amount));
    await record(
      what,
      (s) => s.collect(_opened.id, amount, note: note.text, what: what),
    );
  }
}
