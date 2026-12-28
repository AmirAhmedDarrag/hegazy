import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/spacing.dart';
import '../words/shop_words.dart';
import 'app_amount.dart';

/// One operation: when, what, on which accounts, and by whom.
class OperationItemWidget extends StatelessWidget {
  /// Constructor & Data ########################################################
  const OperationItemWidget({super.key, required this.operation});

  final RecordedOperation operation;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) {
    final o = operation;
    final muted = context.colorScheme.onSurfaceVariant;
    return Column(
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
}
