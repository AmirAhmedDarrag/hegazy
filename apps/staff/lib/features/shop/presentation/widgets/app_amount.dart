import 'package:flutter/material.dart';
import 'package:fonkhana_data/fonkhana_data.dart';

import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/tokens/semantic_colors.dart';

/// An amount in pounds. [signed] colours it as money in or out.
class AppAmount extends StatelessWidget {
  /// Constructor & Data ########################################################
  const AppAmount(
    this.piasters, {
    super.key,
    this.signed = false,
    this.large = false,
  });

  final int piasters;
  final bool signed;
  final bool large;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) {
    final type = context.textTheme;
    final isIn = signed && piasters > 0;
    return Text(
      '${isIn ? '+' : ''}${formatPounds(piasters)}',
      textDirection: TextDirection.ltr,
      style: (large ? type.headlineSmall : type.titleMedium)?.copyWith(
        color: piasters < 0
            ? context.colorScheme.error
            : isIn
            ? SemanticColors.success
            : null,
      ),
    );
  }
}
