import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/base_state.dart';
import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/widgets/app_list_view.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_record_tile.dart';
import '../../../shop/presentation/widgets/app_shop_fields.dart';
import '../../../shop/presentation/words/shop_words.dart';
import '../cubits/sales_cubit.dart';

/// The sales made before, and the way to a new one.
class SalesScreen extends ShopScreen<SalesCubit> {
  /// Constructor & Data ########################################################
  const SalesScreen({super.key});

  @override
  ScreenOptions get screenOptions => ScreenOptions(title: l10n.sectionSales);

  /// Build Methods #############################################################
  @override
  Widget? buildFAB(BuildContext context) => BlocBuilder<SalesCubit, BaseState>(
    builder: (context, _) => cubitOf(context).can(Permission.salesRecord)
        ? FloatingActionButton.extended(
            onPressed: () => AppNavigation.push<void>(Routes.sell),
            icon: const Icon(Icons.add_shopping_cart),
            label: Text(l10n.saleNew),
          )
        : const SizedBox.shrink(),
  );

  @override
  Widget buildReady(BuildContext context, SalesCubit cubit) {
    final all = cubit.all;
    return Padding(
      padding: AppPaddings.allLg,
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.md,
        children: [
          AppSearchField(
            controller: cubit.search,
            hint: l10n.saleSearch,
            onChanged: (_) => cubit.look(),
          ),
          if (all.length == SaleBook.limit)
            Text(l10n.shopNewestOnly('${SaleBook.limit}')),
          Expanded(
            child: all.isEmpty
                ? Text(l10n.saleNone)
                : AppListView.builder(
                    // Room for the button over the last one.
                    padding: AppPaddings.only(bottom: AppSpacing.xxxl * 2),
                    itemCount: all.length,
                    itemBuilder: (context, i) => _sale(all[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _sale(Sale sale) => AppRecordTile(
    key: ValueKey(sale.id),
    title: '${sale.number} · ${sale.items.map((i) => i.name).join('، ')}',
    subtitle: wordsTogether([
      wordsForTime(sale.at),
      if (sale.cancelled)
        l10n.shopCancelled
      else if (sale.returned > 0)
        l10n.saleHasReturn,
    ]),
    trailing: AppAmount(sale.total - sale.returned),
    onTap: () => AppNavigation.push<void>(Routes.sale, extra: sale),
  );
}
