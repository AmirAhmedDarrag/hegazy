import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/widgets/buttons/buttons.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_choices.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';
import '../../../shop/presentation/words/shop_words.dart';
import '../cubits/sale_cubit.dart';

/// One invoice, and bringing goods back from it.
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
          if (cubit.mayReturn)
            if (cubit.isReturning)
              _return(context, cubit)
            else
              AppOutlinedButton(
                label: l10n.kindReturn,
                onPressed: () => cubit.setReturning(on: true),
              ),
        ],
      ),
    );
  }

  Widget _return(BuildContext context, SaleCubit cubit) {
    final sale = cubit.sale;
    return AppSectionCard(
      title: l10n.returnTitle,
      children: [
        for (final i in sale.items)
          if (i.left > 0)
            Row(
              children: [
                Expanded(child: Text(wordsTogether([i.name, ?i.serial]))),
                IconButton(
                  tooltip: l10n.shopLess,
                  icon: const Icon(Icons.remove),
                  onPressed: () => cubit.bring(i, (cubit.back[i.id] ?? 0) - 1),
                ),
                Text(
                  '${cubit.back[i.id] ?? 0} / ${i.left}',
                  textDirection: TextDirection.ltr,
                  style: context.textTheme.titleMedium,
                ),
                IconButton(
                  tooltip: l10n.shopMore,
                  icon: const Icon(Icons.add),
                  onPressed: () => cubit.bring(i, (cubit.back[i.id] ?? 0) + 1),
                ),
              ],
            ),
        AppLine(l10n.returnRefund, AppAmount(cubit.refund, large: true)),
        if (cubit.hasChoice)
          AppChoices(
            options: [
              (l10n.returnFromDrawer, false),
              (l10n.returnFrom(sale.account), true),
            ],
            chosen: cubit.toSameAccount,
            onChosen: (same) => cubit.setSameAccount(same: same),
          )
        else
          Text(
            sale.paidBy == AccountKind.credit
                ? l10n.returnFromDebt
                : l10n.returnCash,
          ),
        AppButton(
          label: l10n.returnDo,
          isLoading: cubit.isBusy,
          onPressed: cubit.giveBack,
        ),
        AppTextButton(
          label: l10n.shopBack,
          onPressed: () => cubit.setReturning(on: false),
        ),
      ],
    );
  }

  /// Event Handlers & UI Logic #################################################
  @override
  void onRecorded(BuildContext context, RecordedState state) =>
      cubitOf(context).setReturning(on: false);
}
