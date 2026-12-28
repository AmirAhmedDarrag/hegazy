import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/overlays/overlay_manager.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/spacing.dart';
import '../../../../core/widgets/buttons/app_text_button.dart';
import '../cubits/shop_cubit.dart';
import '../words/shop_words.dart';
import 'app_amount.dart';

/// One operation: when, what, on which accounts, by whom; and cancelling it.
class OperationItemWidget extends StatelessWidget {
  /// Constructor & Data ########################################################
  const OperationItemWidget({
    super.key,
    required this.operation,
    required this.cubit,
  });

  final RecordedOperation operation;
  final ShopCubit cubit;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) {
    final o = operation;
    final user = cubit.user;
    final muted = context.colorScheme.onSurfaceVariant;
    return Row(
      spacing: AppSpacing.md,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Text(
                wordsTogether([
                  wordsForKind(o.kind),
                  ?o.note,
                  if (o.cancelled) l10n.shopCancelled,
                ]),
                style: context.textTheme.titleSmall?.copyWith(
                  color: o.cancelled ? muted : null,
                ),
              ),
              Wrap(
                spacing: AppSpacing.lg,
                children: [for (final e in o.entries) _move(e)],
              ),
              Text(
                '${wordsForTime(o.at)} · ${o.by}',
                style: context.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
        ),
        if (user != null && o.canBeCancelledBy(user))
          AppTextButton(
            label: l10n.shopCancelIt,
            onPressed: cubit.isBusy ? null : _cancel,
          ),
      ],
    );
  }

  /// As elsewhere, an agent's side is what is left for them. It is a debt, not
  /// money moving, so it has no colour.
  Widget _move(({String account, AccountKind kind, int amount}) e) => Row(
    mainAxisSize: .min,
    spacing: AppSpacing.xs,
    children: e.kind == AccountKind.agent
        ? [
            Text(l10n.moneyLeftFor(e.account)),
            Text(
              '${e.amount < 0 ? '+' : ''}${formatPounds(-e.amount)}',
              textDirection: TextDirection.ltr,
            ),
          ]
        : [Flexible(child: Text(e.account)), AppAmount(e.amount, signed: true)],
  );

  /// Event Handlers & UI Logic #################################################
  Future<void> _cancel() async {
    final o = operation;
    final name = wordsForKind(o.kind);
    final sure = await getIt<OverlayManager>().confirmationDialog(
      title: l10n.shopCancelTitle,
      message: [
        name,
        for (final e in o.entries) '${e.account}: ${formatPounds(e.amount)}',
        l10n.shopCancelBody,
      ].join('\n'),
      confirmText: l10n.shopCancelConfirm,
      cancelText: l10n.shopBack,
    );
    if (sure != true || cubit.isClosed) return;
    await cubit.record(
      l10n.shopCancelOf(name),
      (shop) => shop.cancel(o.id, what: l10n.shopCancelOf(name)),
    );
  }
}
