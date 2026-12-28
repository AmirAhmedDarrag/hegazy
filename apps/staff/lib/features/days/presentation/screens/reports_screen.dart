import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_choices.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';
import '../../../shop/presentation/words/shop_words.dart';
import '../cubits/reports_cubit.dart';

class ReportsScreen extends ShopScreen<ReportsCubit> {
  /// Constructor & Data ########################################################
  const ReportsScreen({super.key});

  @override
  ScreenOptions get screenOptions => ScreenOptions(title: l10n.sectionReports);

  /// Build Methods #############################################################
  @override
  Widget buildReady(BuildContext context, ReportsCubit cubit) {
    final r = cubit.report;
    return SingleChildScrollView(
      padding: AppPaddings.allLg,
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.lg,
        children: [
          AppChoices(
            options: [
              for (final p in ReportPeriod.values)
                (
                  p == ReportPeriod.chosen && cubit.days != null
                      ? l10n.reportFromTo(
                          wordsForDay(cubit.days!.start),
                          wordsForDay(cubit.days!.end),
                        )
                      : p.label,
                  p,
                ),
            ],
            chosen: cubit.period,
            onChosen: (p) => _choose(context, cubit, p),
          ),
          AppSectionCard(
            title: l10n.reportProfits,
            children: [
              AppLine(l10n.saleTotal, AppAmount(r.profit, large: true)),
              AppLine(l10n.sectionSales, AppAmount(r.sales.profit)),
              AppLine(l10n.reportTransfers, AppAmount(r.transfers)),
              AppLine(l10n.sectionRepairs, AppAmount(r.repairs)),
              if (r.repairs != 0) Text(l10n.reportRepairsNote),
              if (r.sales.unknownCost > 0)
                Text(l10n.reportUnknownCost('${r.sales.unknownCost}')),
            ],
          ),
          AppSectionCard(
            title: l10n.sectionSales,
            children: [
              AppLine(l10n.reportInvoices, Text('${r.sales.count}')),
              AppLine(l10n.reportSold, AppAmount(r.sales.sold)),
              AppLine(l10n.kindReturn, AppAmount(r.sales.returned)),
            ],
          ),
          AppSectionCard(
            title: l10n.reportTransfers,
            children: [
              if (r.accounts.isEmpty) Text(l10n.moveNone),
              for (final a in r.accounts) _account(a),
            ],
          ),
          AppSectionCard(
            title: l10n.reportOther,
            children: [
              AppLine(l10n.kindCashIn, AppAmount(r.cashIn)),
              AppLine(l10n.kindCashOut, AppAmount(r.cashOut)),
              AppLine(l10n.reportGoods, AppAmount(r.goodsBought)),
              AppLine(l10n.kindAdjustment, AppAmount(r.differences)),
            ],
          ),
          if (r.days.length > 1)
            AppSectionCard(
              title: l10n.reportDaily,
              children: [
                for (final d in r.days)
                  AppLine(wordsForDay(d.day), AppAmount(d.total)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _account(AccountReport a) => Column(
    crossAxisAlignment: .stretch,
    children: [
      AppLine(l10n.reportAccount(a.name, '${a.count}'), AppAmount(a.moved)),
      AppLine(l10n.moneyProfit, AppAmount(a.profit)),
    ],
  );

  /// Event Handlers & UI Logic #################################################
  Future<void> _choose(
    BuildContext context,
    ReportsCubit cubit,
    ReportPeriod period,
  ) async {
    if (period != ReportPeriod.chosen) return cubit.choose(period);
    final days = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: cubit.days,
    );
    if (days != null && !cubit.isClosed) cubit.choose(period, days);
  }
}
