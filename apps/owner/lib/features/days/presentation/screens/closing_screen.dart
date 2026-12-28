import 'package:flutter/material.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/widgets/buttons/buttons.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/pick_sheet.dart';
import '../../../shop/presentation/words/shop_words.dart';
import '../cubits/closing_cubit.dart';
import '../widgets/day_line_item_widget.dart';

/// The open day so far, and the way to the closed ones.
class ClosingScreen extends ShopScreen<ClosingCubit> {
  /// Constructor & Data ########################################################
  const ClosingScreen({super.key});

  @override
  ScreenOptions get screenOptions => ScreenOptions(title: l10n.sectionClosing);

  /// Build Methods #############################################################
  @override
  Widget buildReady(BuildContext context, ClosingCubit cubit) {
    final day = cubit.day;
    return SingleChildScrollView(
      padding: AppPaddings.allLg,
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.md,
        children: [
          Text(switch (day.since) {
            final since? => l10n.closeSince(wordsForTime(since)),
            null => l10n.closeFromStart,
          }),
          if (cubit.closed.isNotEmpty)
            AppOutlinedButton(
              label: l10n.closeOldDays,
              onPressed: () => _oldDay(cubit),
            ),
          for (final line in day.lines)
            DayLineItemWidget(
              key: ValueKey(line.accountId),
              line: line,
              children: const [],
            ),
        ],
      ),
    );
  }

  /// Event Handlers & UI Logic #################################################
  Future<void> _oldDay(ClosingCubit cubit) async {
    final day = await pickOne(l10n.closeOldDays, [
      for (final d in cubit.closed)
        (l10n.dayClosedAt(wordsForTime(d.at), d.by), d),
    ]);
    if (day != null) {
      await AppNavigation.push<void>(Routes.closedDay, extra: day);
    }
  }
}
