import 'package:flutter/material.dart';

import '../../../../core/base/screen_options.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/overlays/overlay_manager.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/widgets/buttons/buttons.dart';
import '../../../shop/presentation/cubits/shop_cubit.dart';
import '../../../shop/presentation/screens/shop_screen.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';
import '../../../shop/presentation/widgets/app_shop_fields.dart';
import '../../../shop/presentation/widgets/pick_sheet.dart';
import '../../../shop/presentation/words/shop_words.dart';
import '../cubits/closing_cubit.dart';
import '../widgets/day_line_item_widget.dart';

/// Counting the money and closing the day.
class ClosingScreen extends ShopScreen<ClosingCubit> {
  /// Constructor & Data ########################################################
  const ClosingScreen({super.key});

  @override
  ScreenOptions get screenOptions =>
      ScreenOptions(title: l10n.sectionClosing, resizeToAvoidBottomInset: true);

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
              children: [
                if (cubit.mayClose) ...[
                  AppPoundsField(cubit.fieldOf(line), l10n.closeCounted),
                  if (cubit.differenceOf(line) case final difference?)
                    AppLine(
                      l10n.closeDifference,
                      AppAmount(difference, signed: true),
                    ),
                ],
              ],
            ),
          if (cubit.mayClose) ...[
            Text(l10n.closeNote),
            AppButton(
              label: l10n.closeDo,
              isLoading: cubit.isBusy,
              onPressed: () => _close(cubit),
            ),
          ],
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

  Future<void> _close(ClosingCubit cubit) async {
    final day = cubit.day;
    final counted = cubit.counted;
    if (counted == null) return;
    final off = [
      for (final l in day.lines)
        if (counted[l.accountId] case final c? when c != l.expected)
          '${l.name}: ${wordsForSigned(c - l.expected)}',
    ];
    final missed = [
      for (final l in day.lines)
        if (!counted.containsKey(l.accountId)) l.name,
    ];
    final sure = await getIt<OverlayManager>().confirmationDialog(
      title: l10n.closeAsk,
      message: [
        if (off.isEmpty)
          l10n.closeNoDifference
        else ...[
          l10n.closeDifferences,
          ...off,
        ],
        if (missed.isNotEmpty) l10n.closeMissed(missed.join('، ')),
        l10n.closeFinal,
      ].join('\n'),
      confirmText: l10n.closeDo,
      cancelText: l10n.shopBack,
    );
    if ((sure ?? false) && !cubit.isClosed) await cubit.closeDay(day, counted);
  }

  @override
  void onRecorded(BuildContext context, RecordedState state) =>
      cubitOf(context).clear();
}
