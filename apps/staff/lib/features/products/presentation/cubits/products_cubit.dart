import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';

enum ProductFilter {
  all(),
  newDevices(section: ProductSection.device, used: false),
  usedDevices(section: ProductSection.device, used: true),
  accessories(section: ProductSection.accessory),
  stopped(active: false);

  const ProductFilter({this.section, this.used, this.active = true});
  final ProductSection? section;
  final bool? used;
  final bool active;

  String get label => switch (this) {
    all => l10n.shopAll,
    newDevices => l10n.stockNewDevices,
    usedDevices => l10n.stockUsedDevices,
    accessories => l10n.stockAccessories,
    stopped => l10n.stockStoppedOnes,
  };
}

@injectable
class ProductsCubit extends ShopCubit {
  /// Constructor & Data ########################################################
  ProductsCubit(super.shop) {
    look();
  }

  late final search = field();
  ProductFilter filter = ProductFilter.all;
  List<StockItem> items = const [];

  /// Event Handlers ############################################################
  void choose(ProductFilter filter) {
    this.filter = filter;
    look();
    changed();
  }

  /// APIs & Requests ###########################################################
  void look() => follow(
    'items',
    (s) => s.watchItems(
      section: filter.section,
      used: filter.used,
      active: filter.active,
      search: search.text,
    ),
    (now) => items = now,
  );

  Future<({String itemId, String? pieceId})?> find(String code) async {
    final hit = await ask((s) async => (found: await s.findItem(code)));
    if (hit != null && hit.found == null) refuse(l10n.stockNoCode);
    return hit?.found;
  }
}
