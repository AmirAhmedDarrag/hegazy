import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/overlays/overlay_manager.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../money/domain/money_group.dart';
import '../../../lock/presentation/cubits/lock_cubit.dart';
import '../../../session/presentation/cubits/session_cubit.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';
import '../cubits/home_cubit.dart';
import '../widgets/section_item_widget.dart';

/// The shop at a glance, and its sections.
class HomeScreen extends ShopScreen<HomeCubit> {
  /// Constructor & Data ########################################################
  const HomeScreen({super.key});

  @override
  ScreenOptions get screenOptions => ScreenOptions(title: l10n.appTitle);

  static List<(String, IconData, String, Object?)> get _sections => [
    (l10n.sectionSales, Icons.shopping_cart_outlined, Routes.sales, null),
    (
      l10n.sectionWallets,
      Icons.phone_android_outlined,
      Routes.money,
      MoneyGroup.wallets,
    ),
    (
      l10n.sectionMachines,
      Icons.point_of_sale_outlined,
      Routes.money,
      MoneyGroup.machines,
    ),
    (
      l10n.sectionAgents,
      Icons.groups_outlined,
      Routes.money,
      MoneyGroup.agents,
    ),
    (
      l10n.sectionCash,
      Icons.payments_outlined,
      Routes.account,
      (id: FonkhanaDatabase.drawerId, name: l10n.sectionCash),
    ),
    (l10n.sectionCredit, Icons.schedule_outlined, Routes.credit, null),
    (l10n.sectionProducts, Icons.inventory_2_outlined, Routes.products, null),
    (l10n.sectionRepairs, Icons.build_outlined, Routes.repairs, null),
    (
      l10n.sectionMovements,
      Icons.receipt_long_outlined,
      Routes.movements,
      null,
    ),
    (l10n.sectionClosing, Icons.lock_outline, Routes.closing, null),
    (l10n.sectionReports, Icons.bar_chart_outlined, Routes.reports, null),
  ];

  /// Build Methods #############################################################
  @override
  List<Widget> buildAppBarActions(BuildContext context) => [
    for (final (label, icon, action) in [
      (l10n.lockChange, Icons.password, context.read<LockCubit>().change),
      (l10n.lockUnpair, Icons.phonelink_erase, () => _unpair(context)),
    ])
      IconButton(
        tooltip: label,
        icon: Icon(icon, color: context.colorScheme.onPrimary),
        onPressed: action,
      ),
  ];

  @override
  Widget buildReady(BuildContext context, HomeCubit cubit) {
    final shop = context.watch<SessionCubit>().state.watch.link.shop;
    return SingleChildScrollView(
      padding: AppPaddings.allLg,
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.md,
        children: [
          if (shop.isNotEmpty) Text(shop, style: context.textTheme.titleMedium),
          AppSectionCard(
            title: l10n.dayOpen,
            children: [
              AppLine(
                l10n.moneyProfit,
                AppAmount(cubit.today.profit, large: true),
              ),
              AppLine(l10n.reportSold, AppAmount(cubit.today.sales.sold)),
            ],
          ),
          AppSectionCard(
            title: l10n.homeBalances,
            children: [
              AppLine(l10n.moneyDrawer, AppAmount(cubit.drawer)),
              for (final (label, kind) in [
                (l10n.groupVodafone, AccountKind.line),
                (l10n.groupInstapay, AccountKind.instapay),
                (l10n.sectionMachines, AccountKind.machine),
              ])
                if (cubit.sumOf(kind) case final sum?)
                  AppLine(label, AppAmount(sum)),
              // An agent's balance is below zero while the shop owes them.
              if (cubit.sumOf(AccountKind.agent) case final sum?)
                AppLine(l10n.moneyAllAgents, AppAmount(-sum)),
              AppLine(l10n.creditAll, AppAmount(cubit.credit)),
            ],
          ),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              for (final (label, icon, route, extra) in _sections)
                SectionItemWidget(
                  label: label,
                  icon: icon,
                  onTap: () => AppNavigation.push<void>(route, extra: extra),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Event Handlers & UI Logic #################################################
  Future<void> _unpair(BuildContext context) async {
    final sure = await getIt<OverlayManager>().confirmationDialog(
      title: l10n.lockUnpair,
      message: l10n.pairAgainBody,
      confirmText: l10n.lockUnpair,
      cancelText: l10n.shopBack,
    );
    if ((sure ?? false) && context.mounted) {
      await context.read<HomeCubit>().unpair();
    }
  }
}
