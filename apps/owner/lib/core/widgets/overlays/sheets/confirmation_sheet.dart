import 'package:flutter/material.dart';

import '../../../theme/foundations/foundations.dart';
import '../../../utils/screen_extensions.dart';
import '../../../theme/extensions/context_extensions.dart';
import '../../buttons/buttons.dart';

/// Two-action confirmation bottom sheet (cancel / confirm).
class ConfirmationSheet extends StatelessWidget {
  const ConfirmationSheet({
    super.key,
    this.title,
    this.message,
    required this.confirmText,
    required this.cancelText,
  });

  final String? title;
  final String? message;
  final String confirmText;
  final String cancelText;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final textTheme = context.textTheme;
    return Container(
      padding: EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppRadius.lg),
          topRight: Radius.circular(AppRadius.lg),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: .min,
          children: [
            Container(
              width: 40.width,
              height: 4.height,
              margin: EdgeInsets.only(bottom: AppSpacing.lg),
              decoration: BoxDecoration(
                color: scheme.outline,
                borderRadius: BorderRadius.circular(AppRadius.xxxl),
              ),
            ),
            if (title != null) ...[
              Text(title!, style: textTheme.titleLarge),
              SizedBox(height: AppSpacing.md),
            ],
            Icon(
              Icons.help_outline_rounded,
              size: 48.fontSize,
              color: scheme.primary,
            ),
            SizedBox(height: AppSpacing.lg),
            if (message != null) ...[
              Text(
                message!,
                style: textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: .center,
              ),
              SizedBox(height: AppSpacing.xl),
            ] else
              SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: AppOutlinedButton(
                    label: cancelText,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: AppButton(
                    label: confirmText,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
