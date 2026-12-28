import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';
import '../../../shop/presentation/words/shop_words.dart';
import '../../domain/repair_ref.dart';
import '../cubits/repair_cubit.dart';

/// One device in repair.
class RepairScreen extends ShopScreen<RepairCubit> {
  /// Constructor & Data ########################################################
  const RepairScreen({super.key, required this.about});

  final RepairRef about;

  @override
  ScreenOptions get screenOptions => ScreenOptions(
    title: about.number == null
        ? l10n.sectionRepairs
        : l10n.repairNumber('${about.number}'),
  );

  /// Build Methods #############################################################
  @override
  Widget buildReady(BuildContext context, RepairCubit cubit) {
    final r = cubit.repair;
    Widget money(int? amount) => amount == null
        ? Text(l10n.repairCostUnknown)
        : AppAmount(amount, large: true);
    return SingleChildScrollView(
      padding: AppPaddings.allLg,
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.lg,
        children: [
          AppSectionCard(
            title:
                '${l10n.repairNumber('${r.number}')} · '
                '${wordsForStatus(r.status)}',
            children: [
              AppLine(
                l10n.repairCustomer,
                Text(wordsTogether([r.details.customer, ?r.details.phone])),
              ),
              AppLine(l10n.repairDevice, Text(r.details.device)),
              AppLine(l10n.repairFault, Text(r.details.fault)),
              const Divider(),
              AppLine(l10n.repairCost, money(r.details.cost)),
              AppLine(l10n.repairPaid, money(r.paid)),
              if (r.status != RepairStatus.unrepaired)
                AppLine(l10n.repairLeft, money(r.left)),
            ],
          ),
          AppSectionCard(
            title: l10n.repairSteps,
            children: [
              for (final s in r.steps.reversed)
                Text(
                  wordsTogether([
                    wordsForTime(s.at),
                    wordsForStep(s.event),
                    if (s.event == RepairEvent.costChanged)
                      switch (s.cost) {
                        final cost? => formatPounds(cost),
                        null => l10n.repairCostUnknown,
                      },
                    s.by,
                  ]),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
