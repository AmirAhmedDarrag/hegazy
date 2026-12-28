import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/base_state.dart';
import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/widgets/app_list_view.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_choices.dart';
import '../../../shop/presentation/widgets/app_record_tile.dart';
import '../../../shop/presentation/widgets/app_shop_fields.dart';
import '../../../shop/presentation/words/shop_words.dart';
import '../../domain/repair_form.dart';
import '../cubits/repairs_cubit.dart';

/// Devices left for repair.
class RepairsScreen extends ShopScreen<RepairsCubit> {
  /// Constructor & Data ########################################################
  const RepairsScreen({super.key});

  @override
  ScreenOptions get screenOptions => ScreenOptions(title: l10n.sectionRepairs);

  /// Build Methods #############################################################
  @override
  Widget? buildFAB(BuildContext context) =>
      BlocBuilder<RepairsCubit, BaseState>(
        builder: (context, _) => cubitOf(context).can(Permission.repairsRecord)
            ? FloatingActionButton.extended(
                onPressed: () => AppNavigation.push<void>(
                  Routes.repairForm,
                  extra: (action: RepairAction.receive, repair: null),
                ),
                icon: const Icon(Icons.add),
                label: Text(l10n.repairReceive),
              )
            : const SizedBox.shrink(),
      );

  @override
  Widget buildReady(BuildContext context, RepairsCubit cubit) => Padding(
    padding: AppPaddings.allLg,
    child: Column(
      crossAxisAlignment: .stretch,
      spacing: AppSpacing.md,
      children: [
        AppSearchField(
          controller: cubit.search,
          hint: l10n.repairSearch,
          onChanged: (_) => cubit.look(),
          onScanned: (code) => _scanned(cubit, code),
        ),
        if (!cubit.searches)
          AppChoices(
            options: [for (final f in RepairFilter.values) (f.label, f)],
            chosen: cubit.filter,
            onChosen: cubit.choose,
          ),
        if (cubit.all.length == RepairBook.limit)
          Text(l10n.shopNewestOnly('${RepairBook.limit}')),
        Expanded(
          child: cubit.all.isEmpty
              ? Text(l10n.repairNone)
              : AppListView.builder(
                  // Room for the button over the last one.
                  padding: AppPaddings.only(bottom: AppSpacing.xxxl * 2),
                  itemCount: cubit.all.length,
                  itemBuilder: (context, i) => _repair(cubit.all[i]),
                ),
        ),
      ],
    ),
  );

  Widget _repair(Repair r) => AppRecordTile(
    key: ValueKey(r.id),
    title: '${r.number} · ${r.details.device}',
    subtitle: r.details.customer,
    trailing: Text(wordsForStatus(r.status)),
    onTap: () => _open((id: r.id, number: r.number)),
  );

  /// Event Handlers & UI Logic #################################################
  void _open(RepairRef repair) =>
      AppNavigation.push<void>(Routes.repair, extra: repair);

  Future<void> _scanned(RepairsCubit cubit, String code) async {
    final id = await cubit.find(code);
    if (id != null) _open((id: id, number: null));
  }
}
