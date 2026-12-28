import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../shop/presentation/cubits/shop_cubit.dart';
import '../../domain/product_ref.dart';

@injectable
class ProductCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  ProductCubit(super.shop, @factoryParam this._ref) {
    follow('item', (s) => s.watchItem(_ref.id), (now) => details = now);
  }

  final ProductRef _ref;
  late StockDetails details;
}
