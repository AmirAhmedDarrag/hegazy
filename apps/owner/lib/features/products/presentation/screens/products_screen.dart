import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/widgets/app_list_view.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_choices.dart';
import '../../../shop/presentation/widgets/app_record_tile.dart';
import '../../../shop/presentation/widgets/app_search_field.dart';
import '../../../shop/presentation/words/shop_words.dart';
import '../../domain/product_ref.dart';
import '../cubits/products_cubit.dart';

class ProductsScreen extends ShopScreen<ProductsCubit> {
  /// Constructor & Data ########################################################
  const ProductsScreen({super.key});

  @override
  ScreenOptions get screenOptions => ScreenOptions(title: l10n.sectionProducts);

  /// Build Methods #############################################################
  @override
  Widget buildReady(BuildContext context, ProductsCubit cubit) => Padding(
    padding: AppPaddings.allLg,
    child: Column(
      crossAxisAlignment: .stretch,
      spacing: AppSpacing.md,
      children: [
        AppSearchField(
          controller: cubit.search,
          hint: l10n.stockSearch,
          onChanged: (_) => cubit.look(),
          onScanned: (code) => _scanned(cubit, code),
        ),
        AppChoices(
          options: [for (final f in ProductFilter.values) (f.label, f)],
          chosen: cubit.filter,
          onChosen: cubit.choose,
        ),
        Expanded(
          child: cubit.items.isEmpty
              ? Text(l10n.stockNoItems)
              : AppListView.builder(
                  itemCount: cubit.items.length,
                  itemBuilder: (context, i) => _item(cubit.items[i]),
                ),
        ),
      ],
    ),
  );

  Widget _item(StockItem item) => AppRecordTile(
    key: ValueKey(item.id),
    title: wordsForItem(item),
    subtitle: wordsForStock(item),
    trailing: AppAmount(item.price),
    onTap: () => _open((id: item.id, name: item.name, piece: null)),
  );

  /// Event Handlers & UI Logic #################################################
  void _open(ProductRef item) =>
      AppNavigation.push<void>(Routes.product, extra: item);

  Future<void> _scanned(ProductsCubit cubit, String code) async {
    final found = await cubit.find(code);
    if (found == null) return;
    _open((id: found.itemId, name: '', piece: found.pieceId));
  }
}
