import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';

/// One sale, and what is being brought back from it.
@injectable
class SaleCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  SaleCubit(super.shop, @factoryParam this.sale) {
    follow('sale', (s) => s.watchSales(search: '${sale.number}'), (all) {
      sale = all.where((s) => s.id == sale.id).firstOrNull ?? sale;
      back.removeWhere((id, n) {
        final item = sale.items.where((i) => i.id == id).firstOrNull;
        return item == null || item.left < n;
      });
    });
  }

  Sale sale;

  /// How many of each line come back, by its id.
  final back = <int, int>{};
  bool isReturning = false;
  bool toSameAccount = false;

  int get refund =>
      sale.items.fold(0, (sum, i) => sum + (back[i.id] ?? 0) * i.price);

  bool get mayReturn =>
      can(Permission.salesRecord) &&
      !sale.cancelled &&
      sale.items.any((i) => i.left > 0);

  /// Whether the money may go back to where it came in.
  bool get hasChoice =>
      sale.paidBy != AccountKind.drawer &&
      sale.paidBy != AccountKind.credit &&
      can(Permission.recordOf(sale.paidBy));

  /// Event Handlers ############################################################
  void setReturning({required bool on}) {
    isReturning = on;
    back.clear();
    toSameAccount = false;
    changed();
  }

  void bring(SoldItem item, int count) {
    back[item.id] = count.clamp(0, item.left);
    changed();
  }

  void setSameAccount({required bool same}) {
    toSameAccount = same;
    changed();
  }

  /// APIs & Requests ###########################################################
  Future<void> giveBack() async {
    if (back.values.every((n) => n == 0)) return refuse(l10n.returnPick);
    final what = l10n.returnOf('${sale.number}');
    await record(
      what,
      (s) => s.giveBack(
        sale.id,
        {...back},
        toSameAccount: toSameAccount,
        what: what,
      ),
    );
  }
}
