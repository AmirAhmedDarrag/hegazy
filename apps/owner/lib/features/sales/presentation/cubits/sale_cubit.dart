import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../shop/presentation/cubits/shop_cubit.dart';

/// One sale, and what came back from it.
@injectable
class SaleCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  SaleCubit(super.shop, @factoryParam this.sale) {
    follow('sale', (s) => s.watchSales(search: '${sale.number}'), (all) {
      sale = all.where((s) => s.id == sale.id).firstOrNull ?? sale;
    });
  }

  Sale sale;
}
