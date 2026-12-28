import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/widgets/app_list_view.dart';
import '../../../../core/widgets/buttons/buttons.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_choices.dart';
import '../../../shop/presentation/widgets/app_shop_fields.dart';
import '../../../shop/presentation/widgets/operation_item_widget.dart';
import '../../../shop/presentation/widgets/pick_sheet.dart';
import '../../../shop/presentation/words/shop_words.dart';
import '../cubits/movements_cubit.dart';

class MovementsScreen extends ShopScreen<MovementsCubit> {
  /// Constructor & Data ########################################################
  const MovementsScreen({super.key});

  @override
  ScreenOptions get screenOptions =>
      ScreenOptions(title: l10n.sectionMovements);

  /// Build Methods #############################################################
  @override
  Widget buildReady(BuildContext context, MovementsCubit cubit) {
    final shown = cubit.shown;
    return Padding(
      padding: AppPaddings.allLg,
      child: AppListView.separated(
        animated: false,
        // The filters scroll away with the list, to leave it the screen.
        itemCount: shown.length + 1,
        separatorBuilder: (_, _) => const Divider(),
        itemBuilder: (context, i) => i == 0
            ? _filters(cubit)
            : OperationItemWidget(
                key: ValueKey(shown[i - 1].id),
                operation: shown[i - 1],
                cubit: cubit,
              ),
      ),
    );
  }

  Widget _filters(MovementsCubit cubit) => Column(
    crossAxisAlignment: .stretch,
    spacing: AppSpacing.md,
    children: [
      AppOutlinedButton(
        label: _dayWords(cubit, cubit.day),
        onPressed: () => _chooseDay(cubit),
      ),
      AppSearchField(
        controller: cubit.search,
        hint: l10n.moveSearch,
        onChanged: (_) => cubit.look(),
      ),
      AppChoices(
        options: [
          ('${l10n.shopAll} (${cubit.all.length})', ''),
          for (final (name, count) in cubit.groups) ('$name ($count)', name),
        ],
        chosen: cubit.group,
        onChosen: cubit.chooseGroup,
      ),
      if (cubit.all.length == DayBook.movementsLimit)
        Text(l10n.shopNewestOnly('${DayBook.movementsLimit}')),
      if (cubit.shown.isEmpty) Text(l10n.moveNone),
    ],
  );

  /// Event Handlers & UI Logic #################################################
  static String _dayWords(MovementsCubit cubit, String day) => switch (day) {
    MovementsCubit.openDay => l10n.dayOpen,
    MovementsCubit.everyDay => l10n.dayAll,
    _ => switch (cubit.days.where((d) => d.id == day).firstOrNull) {
      final d? => l10n.dayClosedAt(wordsForTime(d.at), d.by),
      null => l10n.dayOpen,
    },
  };

  Future<void> _chooseDay(MovementsCubit cubit) async {
    final day = await pickOne(l10n.dayPick, [
      for (final d in [
        MovementsCubit.openDay,
        MovementsCubit.everyDay,
        for (final d in cubit.days) d.id,
      ])
        (_dayWords(cubit, d), d),
    ]);
    if (day != null && !cubit.isClosed) cubit.chooseDay(day);
  }
}
