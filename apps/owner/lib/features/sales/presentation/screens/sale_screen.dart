import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';
import '../../../shop/presentation/words/shop_words.dart';
import '../cubits/sale_cubit.dart';

/// One invoice, and what came back from it.
class SaleScreen extends ShopScreen<SaleCubit> {
  /// Constructor & Data ########################################################
  const SaleScreen({super.key, required this.number});

  final int number;

  @override
  ScreenOptions get screenOptions =>
      ScreenOptions(title: l10n.saleNumber('$number'));

  /// Build Methods #############################################################
  @override
  Widget buildReady(BuildContext context, SaleCubit cubit) {
    final sale = cubit.sale;
    return SingleChildScrollView(
      padding: AppPaddings.allLg,
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.lg,
        children: [
          Text(
            wordsTogether([
              if (sale.cancelled) l10n.shopCancelled,
              wordsForTime(sale.at),
              sale.by,
              wordsForPayment(sale),
              if (sale.paidBy == AccountKind.line ||
                  sale.paidBy == AccountKind.machine)
                sale.account,
              ?sale.customer,
              ?sale.phone,
            ]),
          ),
          AppSectionCard(
            children: [
              for (final i in sale.items)
                AppLine(
                  wordsTogether([
                    i.name,
                    ?i.serial,
                    '\u2066${i.quantity}\u00A0×\u00A0${formatPounds(i.price)}\u2069',
                    if (i.returned > 0) l10n.returnCame('${i.returned}'),
                  ]),
                  AppAmount(i.quantity * i.price),
                ),
              const Divider(),
              AppLine(l10n.saleTotal, AppAmount(sale.total, large: true)),
              for (final r in sale.returns)
                AppLine(
                  wordsTogether([
                    l10n.kindReturn,
                    if (r.cancelled) l10n.shopCancelled,
                    wordsForTime(r.at),
                    r.by,
                  ]),
                  AppAmount(-r.total),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
