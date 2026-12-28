import 'package:flutter/material.dart';

import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/foundations.dart';

/// A titled part of a screen.
class AppSectionCard extends StatelessWidget {
  /// Constructor & Data ########################################################
  const AppSectionCard({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) => Container(
    padding: AppPaddings.allLg,
    decoration: BoxDecoration(
      color: context.colorScheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      border: Border.all(color: context.colorScheme.outline),
    ),
    child: Column(
      crossAxisAlignment: .stretch,
      spacing: AppSpacing.md,
      children: [
        if (title case final title?)
          Text(title, style: context.textTheme.titleMedium),
        ...children,
      ],
    ),
  );
}

/// A label with its value at the other end.
class AppLine extends StatelessWidget {
  /// Constructor & Data ########################################################
  const AppLine(this.label, this.value, {super.key});

  final String label;
  final Widget value;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.md,
    children: [
      Expanded(
        flex: 3,
        child: Text(
          label,
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      // An amount is never cut; words may take a second line.
      if (value is Text)
        Expanded(
          flex: 2,
          child: Align(alignment: AlignmentDirectional.centerEnd, child: value),
        )
      else
        value,
    ],
  );
}
