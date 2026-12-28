import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/widgets/buttons/buttons.dart';
import '../../../../core/widgets/form_fields/app_text_field.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_shop_fields.dart';
import '../../domain/repair_form.dart';
import '../cubits/repair_form_cubit.dart';

class RepairFormScreen extends ShopScreen<RepairFormCubit> {
  /// Constructor & Data ########################################################
  const RepairFormScreen({super.key, required this.form});

  final RepairForm form;

  @override
  ScreenOptions get screenOptions => ScreenOptions(
    title: switch (form.action) {
      RepairAction.receive => l10n.repairReceive,
      RepairAction.edit => l10n.shopEdit,
      RepairAction.pay => l10n.repairPayment,
      RepairAction.unrepaired => l10n.repairGiveBack,
    },
    resizeToAvoidBottomInset: true,
  );

  /// Build Methods #############################################################
  @override
  Widget buildReady(BuildContext context, RepairFormCubit cubit) {
    final repair = form.repair;
    return SingleChildScrollView(
      padding: AppPaddings.allLg,
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.lg,
        children: [
          ...switch (form.action) {
            RepairAction.receive || RepairAction.edit => [
              _text(cubit.customer, l10n.customerName),
              _text(cubit.phone, l10n.customerPhone, TextInputType.phone),
              _text(cubit.device, l10n.repairDevice),
              _text(cubit.fault, l10n.repairFault),
              AppPoundsField(cubit.cost, l10n.repairAgreed),
              if (repair == null) AppPoundsField(cubit.money, l10n.repairPaid),
              Text(switch (cubit.left) {
                final left? => l10n.repairLeftIs(formatPounds(left)),
                null => l10n.repairCostLater,
              }, style: context.textTheme.titleSmall),
            ],
            RepairAction.pay => [
              if (repair?.left case final left?)
                Text(l10n.repairLeftIs(formatPounds(left))),
              AppPoundsField(cubit.money, l10n.moneyAmount),
            ],
            RepairAction.unrepaired => [
              if (repair!.paid == 0)
                Text(l10n.repairPaidNothing)
              else ...[
                Text(l10n.repairPaidSome(formatPounds(repair.paid))),
                AppPoundsField(cubit.money, l10n.returnRefund),
              ],
            ],
          },
          AppButton(
            label: switch (form.action) {
              RepairAction.receive => l10n.repairReceive,
              RepairAction.unrepaired => l10n.repairGiveBack,
              _ => l10n.shopSave,
            },
            isLoading: cubit.isBusy,
            onPressed: cubit.save,
          ),
        ],
      ),
    );
  }

  Widget _text(
    TextEditingController controller,
    String label, [
    TextInputType? keyboard,
  ]) => AppTextField(
    controller: controller,
    hintText: label,
    labelText: label,
    keyboardType: keyboard,
  );

  /// Event Handlers & UI Logic #################################################
  @override
  void onRecorded(BuildContext context, RecordedState state) =>
      AppNavigation.pop();
}
