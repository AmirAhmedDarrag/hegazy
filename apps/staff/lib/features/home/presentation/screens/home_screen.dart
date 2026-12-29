import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../shop/presentation/words/shop_words.dart';
import '../../../../core/base/base_screen.dart';
import '../../../../core/base/base_state.dart';
import '../../../../core/base/screen_options.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/overlays/overlay_manager.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../money/domain/money_group.dart';
import '../../../session/presentation/cubits/entry_cubit.dart';
import '../../../session/presentation/cubits/session_cubit.dart';
import '../widgets/app_send_card.dart';
import '../widgets/section_item_widget.dart';

/// The shop's sections, those this user may open.
class HomeScreen extends BaseScreen<EntryCubit, BaseState> {
  /// Constructor & Data ########################################################
  const HomeScreen({super.key});

  @override
  ScreenOptions get screenOptions => ScreenOptions(title: l10n.appTitle);

  static List<(String, IconData, List<Permission>, String, Object?)>
  get _sections => [
    (
      l10n.sectionSales,
      Icons.shopping_cart_outlined,
      const [Permission.salesView],
      Routes.sales,
      null,
    ),
    (
      l10n.sectionWallets,
      Icons.phone_android_outlined,
      const [Permission.vodafoneView, Permission.instapayView],
      Routes.money,
      MoneyGroup.wallets,
    ),
    (
      l10n.sectionMachines,
      Icons.point_of_sale_outlined,
      const [Permission.machinesView],
      Routes.money,
      MoneyGroup.machines,
    ),
    (
      l10n.sectionAgents,
      Icons.groups_outlined,
      const [Permission.agentsView],
      Routes.money,
      MoneyGroup.agents,
    ),
    (
      l10n.sectionCash,
      Icons.payments_outlined,
      const [Permission.cashView],
      Routes.account,
      (id: FonkhanaDatabase.drawerId, name: l10n.sectionCash),
    ),
    (
      l10n.sectionCredit,
      Icons.schedule_outlined,
      const [Permission.creditView],
      Routes.credit,
      null,
    ),
    (
      l10n.sectionProducts,
      Icons.inventory_2_outlined,
      const [Permission.productsView],
      Routes.products,
      null,
    ),
    (
      l10n.sectionRepairs,
      Icons.build_outlined,
      const [Permission.repairsView],
      Routes.repairs,
      null,
    ),
    (
      l10n.sectionMovements,
      Icons.receipt_long_outlined,
      const [Permission.movementsView],
      Routes.movements,
      null,
    ),
    (
      l10n.sectionClosing,
      Icons.lock_outline,
      const [Permission.closingView],
      Routes.closing,
      null,
    ),
    (
      l10n.sectionReports,
      Icons.bar_chart_outlined,
      const [Permission.profitView],
      Routes.reports,
      null,
    ),
  ];

  /// Build Methods #############################################################
  @override
  List<Widget> buildAppBarActions(BuildContext context) => [
    IconButton(
      tooltip: l10n.signOut,
      icon: Icon(Icons.logout, color: context.colorScheme.onPrimary),
      onPressed: () => _signOut(context),
    ),
  ];

  @override
  Widget buildBody(BuildContext context) {
    final link = context.watch<SessionCubit>().link;
    final user = link.user;
    if (user == null) return const SizedBox();
    return SingleChildScrollView(
      padding: AppPaddings.allLg,
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.md,
        children: [
          AppSendCard(
            title: wordsTogether([
              if (link.shop.isNotEmpty) link.shop,
              user.name,
            ]),
          ),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              for (final (label, icon, needs, route, extra) in _sections)
                if (needs.any(user.can))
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
  Future<void> _signOut(BuildContext context) async {
    final sure = await getIt<OverlayManager>().confirmationDialog(
      title: l10n.signOut,
      message: l10n.signOutBody,
      confirmText: l10n.signOut,
      cancelText: l10n.shopBack,
    );
    if ((sure ?? false) && context.mounted) {
      await context.read<EntryCubit>().signOut();
    }
  }
}
