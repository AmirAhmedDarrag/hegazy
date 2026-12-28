import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/widgets/app_list_view.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';
import '../../../shop/presentation/words/shop_words.dart';
import '../cubits/closed_day_cubit.dart';
import '../widgets/day_line_item_widget.dart';

class ClosedDayScreen extends ShopScreen<ClosedDayCubit> {
  /// Constructor & Data ########################################################
  const ClosedDayScreen({super.key, required this.day});

  final ClosedDay day;

  @override
  ScreenOptions get screenOptions =>
      ScreenOptions(title: l10n.dayClosedAt(wordsForTime(day.at), day.by));

  /// Build Methods #############################################################
  @override
  Widget buildReady(BuildContext context, ClosedDayCubit cubit) =>
      AppListView.separated(
        padding: AppPaddings.allLg,
        itemCount: cubit.lines.length,
        separatorBuilder: (_, _) => SizedBox(height: AppSpacing.md),
        itemBuilder: (context, i) => _line(cubit.lines[i]),
      );

  Widget _line(DayLine line) => DayLineItemWidget(
    line: line,
    children: [
      AppLine(l10n.closeCounted, switch (line.counted) {
        final counted? => AppAmount(counted),
        null => Text(l10n.closeNotCounted),
      }),
      AppLine(l10n.closeDifference, AppAmount(line.difference, signed: true)),
    ],
  );
}
