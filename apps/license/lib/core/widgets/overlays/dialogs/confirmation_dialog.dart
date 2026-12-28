import 'package:flutter/material.dart';

import '../../../theme/foundations/foundations.dart';
import '../../../theme/extensions/context_extensions.dart';
import '../../buttons/buttons.dart';

class ConfirmationDialog extends StatelessWidget {
  const ConfirmationDialog({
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
    final textTheme = context.textTheme;
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      content: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: [
          if (title != null) ...[
            Text(title!, style: textTheme.titleLarge, textAlign: .center),
            SizedBox(height: AppSpacing.md),
          ],
          if (message != null)
            Text(
              message!,
              style: textTheme.bodyLarge?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
              textAlign: .center,
            ),
        ],
      ),
      actions: [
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
    );
  }
}
