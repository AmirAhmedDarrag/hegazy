import 'package:flutter/material.dart';

import '../../../theme/foundations/foundations.dart';
import '../../../utils/screen_extensions.dart';
import '../../../theme/extensions/context_extensions.dart';
import '../../buttons/buttons.dart';

class SuccessDialog extends StatelessWidget {
  const SuccessDialog({
    super.key,
    this.title,
    this.message,
    required this.okText,
  });

  final String? title;
  final String? message;
  final String okText;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final textTheme = context.textTheme;
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      content: Column(
        mainAxisSize: .min,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 56.fontSize,
            color: scheme.secondary,
          ),
          SizedBox(height: AppSpacing.lg),
          if (title != null) ...[
            Text(title!, style: textTheme.titleLarge, textAlign: .center),
            SizedBox(height: AppSpacing.md),
          ],
          if (message != null)
            Text(
              message!,
              style: textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              textAlign: .center,
            ),
        ],
      ),
      actions: [
        AppButton(
          label: okText,
          onPressed: () => Navigator.of(context).pop(),
          width: double.infinity,
        ),
      ],
    );
  }
}
