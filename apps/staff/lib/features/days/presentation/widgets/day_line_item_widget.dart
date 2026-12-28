import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../shop/presentation/widgets/app_amount.dart';
import '../../../shop/presentation/widgets/app_section_card.dart';

/// One account over a day, and what was counted in it.
class DayLineItemWidget extends StatelessWidget {
  /// Constructor & Data ########################################################
  const DayLineItemWidget({
    super.key,
    required this.line,
    required this.children,
  });

  final DayLine line;
  final List<Widget> children;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) => AppSectionCard(
    title: line.name,
    children: [
      AppLine(l10n.closeOpened, AppAmount(line.opened)),
      AppLine(l10n.closeIn, AppAmount(line.moneyIn)),
      AppLine(l10n.closeOut, AppAmount(line.moneyOut)),
      AppLine(l10n.closeExpected, AppAmount(line.expected)),
      ...children,
    ],
  );
}
