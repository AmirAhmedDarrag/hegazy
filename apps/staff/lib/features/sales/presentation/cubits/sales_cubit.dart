import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../shop/presentation/cubits/shop_cubit.dart';

/// The sales made before.
@injectable
class SalesCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  SalesCubit(super.shop) {
    look();
  }

  late final search = field();
  List<Sale> all = const [];

  /// APIs & Requests ###########################################################
  void look() => follow(
    'sales',
    (s) => s.watchSales(search: search.text),
    (now) => all = now,
  );
}
