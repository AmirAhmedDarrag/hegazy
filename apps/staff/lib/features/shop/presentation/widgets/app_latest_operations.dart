import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/localization/app_l10n.dart';
import '../cubits/shop_cubit.dart';
import 'app_section_card.dart';
import 'operation_item_widget.dart';

class AppLatestOperations extends StatelessWidget {
  /// Constructor & Data ########################################################
  const AppLatestOperations(this.operations, this.cubit, {super.key});

  final List<RecordedOperation> operations;
  final ShopCubit cubit;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) => AppSectionCard(
    title: l10n.moneyLatest,
    children: [
      if (operations.isEmpty) Text(l10n.moneyNoOperations),
      for (final o in operations)
        OperationItemWidget(key: ValueKey(o.id), operation: o, cubit: cubit),
    ],
  );
}
