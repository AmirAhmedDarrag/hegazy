import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';
import '../../domain/product_form.dart';

@injectable
class ProductCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  ProductCubit(super.shop, @factoryParam this._ref) {
    follow('item', (s) => s.watchItem(_ref.id), (now) => details = now);
  }

  final ProductRef _ref;
  late StockDetails details;

  bool get records => can(Permission.productsRecord);

  /// APIs & Requests ###########################################################
  Future<void> setActive({required bool active}) {
    final name = details.item.name;
    final what = active ? l10n.stockResumeOf(name) : l10n.stockStopOf(name);
    return record(
      what,
      (s) => s.setItemActive(_ref.id, active: active, what: what),
    );
  }
}
