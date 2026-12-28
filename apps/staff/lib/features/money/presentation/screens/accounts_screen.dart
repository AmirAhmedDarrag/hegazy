import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/widgets/app_list_view.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_record_tile.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';
import '../../domain/money_group.dart';
import '../cubits/accounts_cubit.dart';

class AccountsScreen extends ShopScreen<AccountsCubit> {
  /// Constructor & Data ########################################################
  const AccountsScreen({super.key, required this.group});

  final MoneyGroup group;

  @override
  ScreenOptions get screenOptions => ScreenOptions(
    title: switch (group) {
      MoneyGroup.wallets => l10n.sectionWallets,
      MoneyGroup.machines => l10n.sectionMachines,
      MoneyGroup.agents => l10n.sectionAgents,
    },
  );

  /// Build Methods #############################################################
  @override
  Widget buildReady(BuildContext context, AccountsCubit cubit) {
    final all = cubit.shown;
    if (all.isEmpty) {
      return Center(child: Text(l10n.moneyNoAccounts, textAlign: .center));
    }
    final summed = [
      for (final a in all)
        if (a.account.kind == AccountKind.line ||
            a.account.kind == AccountKind.agent)
          a.balance,
    ];
    return Column(
      children: [
        if (summed.length > 1)
          Padding(
            padding: AppPaddings.hLgVMd,
            child: AppLine(
              group == MoneyGroup.agents
                  ? l10n.moneyAllAgents
                  : l10n.moneyAllLines,
              AppAmount(summed.reduce((a, b) => a + b)),
            ),
          ),
        Expanded(
          child: AppListView.builder(
            padding: AppPaddings.allLg,
            itemCount: all.length,
            itemBuilder: (context, i) {
              final (:account, :balance) = all[i];
              return AppRecordTile(
                key: ValueKey(account.id),
                title: account.name,
                subtitle: account.active
                    ? account.phone
                    : l10n.moneyAccountIsClosed,
                trailing: AppAmount(balance),
                onTap: () => AppNavigation.push<void>(
                  Routes.account,
                  extra: (id: account.id, name: account.name),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
