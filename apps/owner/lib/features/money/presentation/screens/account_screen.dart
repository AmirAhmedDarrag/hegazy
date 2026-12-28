import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';
import '../../../shop/presentation/widgets/app_latest_operations.dart';
import '../../domain/money_group.dart';
import '../cubits/account_cubit.dart';

/// What one account holds, and its newest operations.
class AccountScreen extends ShopScreen<AccountCubit> {
  /// Constructor & Data ########################################################
  const AccountScreen({super.key, required this.account});

  final AccountRef account;

  @override
  ScreenOptions get screenOptions => ScreenOptions(title: account.name);

  /// Build Methods #############################################################
  @override
  Widget buildReady(BuildContext context, AccountCubit cubit) {
    final isAgent = cubit.account?.kind == AccountKind.agent;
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
          if (!(cubit.account?.active ?? true)) Text(l10n.moneyClosedNote),
          AppLatestOperations(cubit.latest),
        ],
      ),
    );
  }
}
