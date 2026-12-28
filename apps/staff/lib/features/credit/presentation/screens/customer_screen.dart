import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/widgets/buttons/buttons.dart';
import '../../../../core/widgets/form_fields/app_text_field.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_latest_operations.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';
import '../../../shop/presentation/widgets/app_shop_fields.dart';
import '../cubits/customer_cubit.dart';

class CustomerScreen extends ShopScreen<CustomerCubit> {
  /// Constructor & Data ########################################################
  const CustomerScreen({super.key, required this.customer});

  final CustomerDebt customer;

  @override
  ScreenOptions get screenOptions =>
      ScreenOptions(title: customer.name, resizeToAvoidBottomInset: true);

  /// Build Methods #############################################################
  @override
  Widget buildReady(BuildContext context, CustomerCubit cubit) {
    final owed = cubit.customer.owed;
    return SingleChildScrollView(
      padding: AppPaddings.allLg,
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.lg,
        children: [
          AppLine(l10n.creditOwes, AppAmount(owed, large: true)),
          if (owed <= 0)
            Text(l10n.creditNothing)
          else if (!cubit.can(Permission.creditRecord))
            Text(l10n.shopViewOnly)
          else
            AppSectionCard(
              title: l10n.creditCollect,
              children: [
                AppPoundsField(cubit.amountField, l10n.moneyAmount),
                AppTextButton(
                  label: l10n.shopAllOfIt(formatPounds(owed)),
                  onPressed: () => cubit.amountField.text = formatPounds(owed),
                ),
                AppTextField(controller: cubit.note, hintText: l10n.shopNote),
                if (cubit.after case final after?)
                  AppLine(l10n.creditAfter, AppAmount(after)),
                AppButton(
                  label: l10n.creditCollect,
                  isLoading: cubit.isBusy,
                  onPressed: cubit.collect,
                ),
              ],
            ),
          AppLatestOperations(cubit.latest, cubit),
        ],
      ),
    );
  }

  /// Event Handlers & UI Logic #################################################
  @override
  void onRecorded(BuildContext context, RecordedState state) =>
      cubitOf(context).clear();
}
