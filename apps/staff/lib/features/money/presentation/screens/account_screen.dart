import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/widgets/buttons/buttons.dart';
import '../../../../core/widgets/form_fields/app_text_field.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_choices.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';
import '../../../shop/presentation/widgets/app_shop_fields.dart';
import '../../../shop/presentation/widgets/app_latest_operations.dart';
import '../../domain/money_group.dart';
import '../cubits/account_cubit.dart';
import '../money_form.dart';

/// Records money on one account.
class AccountScreen extends ShopScreen<AccountCubit> {
  /// Constructor & Data ########################################################
  const AccountScreen({super.key, required this.account});

  final AccountRef account;

  @override
  ScreenOptions get screenOptions =>
      ScreenOptions(title: account.name, resizeToAvoidBottomInset: true);

  /// Build Methods #############################################################
  @override
  Widget buildReady(BuildContext context, AccountCubit cubit) {
    final isAgent = cubit.account.kind == AccountKind.agent;
    return SingleChildScrollView(
      padding: AppPaddings.allLg,
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.lg,
        children: [
          AppLine(
            isAgent ? l10n.moneyLeftForAgent : l10n.moneyBalance,
            AppAmount(isAgent ? -cubit.balance : cubit.balance, large: true),
          ),
          if (!cubit.account.active)
            Text(l10n.moneyClosedNote)
          else if (!cubit.mayRecord)
            Text(l10n.shopViewOnly)
          else
            _record(context, cubit),
          AppLatestOperations(cubit.latest, cubit),
        ],
      ),
    );
  }

  Widget _record(BuildContext context, AccountCubit cubit) {
    final form = cubit.form;
    return AppSectionCard(
      children: [
        AppChoices(
          options: [
            for (final f in MoneyForm.of(cubit.account.kind)) (f.label, f),
          ],
          chosen: form,
          onChosen: cubit.choose,
        ),
        if (form == MoneyForm.agentTopUp) ...[
          Text(l10n.moneyWhichMachine),
          AppChoices(
            options: [for (final m in cubit.machines) (m.name, m.id)],
            chosen: cubit.machine,
            onChosen: cubit.chooseMachine,
          ),
        ],
        AppPoundsField(cubit.first, form.first),
        if (form.second case final label?) AppPoundsField(cubit.second, label),
        if (form == MoneyForm.agentPayment && cubit.balance < 0)
          AppTextButton(
            label: l10n.shopAllOfIt(formatPounds(-cubit.balance)),
            onPressed: () => cubit.first.text = formatPounds(-cubit.balance),
          ),
        if (form.canBeCredit && cubit.mayCredit) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilterChip(
              label: Text(l10n.moneyPayLater),
              selected: cubit.onCredit,
              onSelected: (on) => cubit.setCredit(on: on),
            ),
          ),
          if (cubit.onCredit) AppCustomerFields(cubit),
        ],
        AppTextField(
          controller: cubit.note,
          hintText: form.needsNote ? l10n.moneyReason : l10n.shopNote,
        ),
        if (cubit.preview case final preview?) ...[
          for (final (name, balance) in preview.after)
            AppLine(l10n.moneyAfter(name), AppAmount(balance)),
          if (preview.profit case final profit?)
            AppLine(
              profit < 0 ? l10n.moneyLoss : l10n.moneyProfit,
              AppAmount(profit, signed: true),
            ),
          if (preview.after.any((a) => a.$2 < 0))
            Text(l10n.moneyBelowZero, style: context.textStyles.bodySmallError),
        ],
        AppButton(
          label: l10n.shopRecord,
          isLoading: cubit.isBusy,
          onPressed: cubit.save,
        ),
      ],
    );
  }

  /// Event Handlers & UI Logic #################################################
  @override
  void onRecorded(BuildContext context, RecordedState state) =>
      cubitOf(context).clear();
}
