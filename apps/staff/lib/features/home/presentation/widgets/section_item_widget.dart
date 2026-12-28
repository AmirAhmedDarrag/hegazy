import 'package:flutter/material.dart';

import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/utils/screen_extensions.dart';

class SectionItemWidget extends StatelessWidget {
  /// Constructor & Data ########################################################
  const SectionItemWidget({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) => SizedBox(
    // Two in a row.
    width: (context.width - AppSpacing.lg * 2 - AppSpacing.md - 1) / 2,
    child: Material(
      color: context.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: context.colorScheme.outline),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Padding(
          padding: AppPaddings.allLg,
          child: Column(
            crossAxisAlignment: .start,
            spacing: AppSpacing.md,
            children: [
              Icon(icon, size: 28.radius, color: context.colorScheme.primary),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleSmall,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
