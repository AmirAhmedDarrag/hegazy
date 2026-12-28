import 'dart:convert';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/base/base_screen.dart';
import '../../../../core/base/base_state.dart';
import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/paddings.dart';
import '../../../../core/theme/foundations/spacing.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/app_list_view.dart';
import '../../../../core/widgets/loaders/app_loader.dart';
import '../../domain/customer.dart';
import '../cubits/customers_cubit.dart';
import '../widgets/customer_item_widget.dart';

class CustomersScreen extends BaseScreen<CustomersCubit, BaseState> {
  /// Constructor & Data ########################################################
  const CustomersScreen({super.key});

  @override
  ScreenOptions get screenOptions =>
      ScreenOptions(title: l10n.licenseCustomers);

  /// Lifecycle Methods #########################################################
  @override
  void onInit(BuildContext context) => context.read<CustomersCubit>().load();

  /// Build Methods #############################################################
  @override
  List<Widget> buildAppBarActions(BuildContext context) => [
    IconButton(
      tooltip: l10n.licenseReset,
      color: context.colorScheme.onPrimary,
      icon: const Icon(Icons.lock_reset),
      onPressed: () => AppNavigation.push<void>(Routes.reset),
    ),
    Builder(
      builder: (context) => IconButton(
        tooltip: l10n.licenseBackup,
        color: context.colorScheme.onPrimary,
        icon: const Icon(Icons.save_alt),
        onPressed: () => context.read<CustomersCubit>().backup(),
      ),
    ),
  ];

  @override
  Widget buildBody(BuildContext context) =>
      BlocBuilder<CustomersCubit, BaseState>(
        buildWhen: (_, state) => state is CustomersState,
        builder: (context, state) {
          if (state is! CustomersState) return const Center(child: AppLoader());
          final customers = state.customers;
          if (customers.isEmpty) {
            return Center(
              child: Text(
                l10n.licenseNoCustomers,
                style: context.textTheme.bodyLarge,
              ),
            );
          }
          return AppListView.separated(
            padding: AppPaddings.allLg,
            itemCount: customers.length,
            separatorBuilder: (_, _) => SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, i) => CustomerItemWidget(
              customer: customers[i],
              onTap: () => _open(context, Routes.customer, customers[i]),
            ),
          );
        },
      );

  @override
  Widget buildBottomBar(BuildContext context) => SafeArea(
    child: Padding(
      padding: AppPaddings.allLg,
      child: AppButton.iconLeading(
        label: l10n.licenseNew,
        icon: Icons.add,
        onPressed: () => _open(context, Routes.issue),
      ),
    ),
  );

  /// Event Handlers & UI Logic #################################################
  Future<void> _open(
    BuildContext context,
    String route, [
    Customer? customer,
  ]) async {
    await AppNavigation.push<void>(route, extra: customer);
    if (context.mounted) await context.read<CustomersCubit>().load();
  }

  @override
  void onBlocStateChanged(BuildContext context, BaseState state) {
    if (state is! BackupReadyState) return;
    final box = context.findRenderObject()! as RenderBox;
    SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(utf8.encode(state.text), mimeType: 'application/json'),
        ],
        fileNameOverrides: ['fonkhana-license-backup.json'],
        sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }
}
