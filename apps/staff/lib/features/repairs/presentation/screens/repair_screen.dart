import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/overlays/overlay_manager.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/widgets/buttons/buttons.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';
import '../../../shop/presentation/words/shop_words.dart';
import '../../domain/repair_form.dart';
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
          if (cubit.records) _actions(cubit, r),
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

  Widget _actions(RepairCubit cubit, Repair r) {
    final ready = r.status == RepairStatus.ready;
    if (r.status.isClosed) {
      return cubit.can(Permission.cancel)
          ? AppOutlinedButton(
              label: l10n.repairReopen,
              isLoading: cubit.isBusy,
              onPressed: cubit.reopen,
            )
          : const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: .stretch,
      spacing: AppSpacing.sm,
      children: [
        AppButton(
          label: l10n.repairDeliver,
          isLoading: cubit.isBusy,
          onPressed: () => _deliver(cubit, r),
        ),
        AppOutlinedButton(
          label: ready ? l10n.repairNotReady : l10n.repairBecameReady,
          isDisabled: cubit.isBusy,
          onPressed: () => cubit.setReady(ready: !ready),
        ),
        if (r.left != 0)
          AppOutlinedButton(
            label: l10n.repairPayment,
            onPressed: () => _form(RepairAction.pay, r),
          ),
        AppOutlinedButton(
          label: l10n.shopEdit,
          onPressed: () => _form(RepairAction.edit, r),
        ),
        AppOutlinedButton(
          label: l10n.repairGiveBack,
          onPressed: () => _form(RepairAction.unrepaired, r),
        ),
      ],
    );
  }

  /// Event Handlers & UI Logic #################################################
  void _form(RepairAction action, Repair repair) => AppNavigation.push<void>(
    Routes.repairForm,
    extra: (action: action, repair: repair),
  );

  Future<void> _deliver(RepairCubit cubit, Repair r) async {
    final left = r.left;
    if (left == null) return cubit.refuse(l10n.repairCostFirst);
    final sure = await getIt<OverlayManager>().confirmationDialog(
      title: l10n.repairDeliverAsk(r.details.device),
      message: left > 0
          ? l10n.repairCollect(r.details.customer, formatPounds(left))
          : l10n.repairAllPaid(r.details.customer),
      confirmText: l10n.repairDeliver,
      cancelText: l10n.shopBack,
    );
    if ((sure ?? false) && !cubit.isClosed) await cubit.deliver(left);
  }
}
