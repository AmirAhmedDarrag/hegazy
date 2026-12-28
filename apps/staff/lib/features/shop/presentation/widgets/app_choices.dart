import 'package:flutter/material.dart';

import '../../../../core/theme/foundations/spacing.dart';

/// One of a few things, all in sight.
class AppChoices<T> extends StatelessWidget {
  /// Constructor & Data ########################################################
  const AppChoices({
    super.key,
    required this.options,
    required this.chosen,
    required this.onChosen,
  });

  final List<(String, T)> options;
  final T? chosen;
  final ValueChanged<T> onChosen;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.xs,
    children: [
      for (final (label, value) in options)
        ChoiceChip(
          label: Text(label),
          showCheckmark: false,
          selected: value == chosen,
          onSelected: (_) => onChosen(value),
        ),
    ],
  );
}
