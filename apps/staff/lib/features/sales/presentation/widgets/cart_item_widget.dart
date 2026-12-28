import 'package:flutter/material.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/spacing.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';
import '../../../shop/presentation/widgets/app_shop_fields.dart';
import '../cubits/sell_cubit.dart';

class CartItemWidget extends StatelessWidget {
  /// Constructor & Data ########################################################
  const CartItemWidget({super.key, required this.line, required this.cubit});

  final CartLine line;
  final SellCubit cubit;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) => AppSectionCard(
    children: [
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(line.item.name, style: context.textTheme.titleSmall),
                if (line.piece case final piece?)
                  Text(piece.serial, textDirection: TextDirection.ltr),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.shopRemove,
            icon: const Icon(Icons.close),
            onPressed: () => cubit.remove(line),
          ),
        ],
      ),
      Row(
        spacing: AppSpacing.sm,
        children: [
          Expanded(child: AppPoundsField(line.price, l10n.stockPrice)),
          if (line.piece == null) ...[
            IconButton(
              tooltip: l10n.shopLess,
              icon: const Icon(Icons.remove),
              onPressed: line.quantity == 1 ? null : () => cubit.fewer(line),
            ),
            Text('${line.quantity}', style: context.textTheme.titleMedium),
            IconButton(
              tooltip: l10n.shopMore,
              icon: const Icon(Icons.add),
              onPressed: () => cubit.take(line.item.id),
            ),
          ],
          AppAmount(line.total),
        ],
      ),
    ],
  );
}
