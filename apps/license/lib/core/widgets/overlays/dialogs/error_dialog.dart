import 'package:flutter/material.dart';

import '../../../theme/foundations/foundations.dart';
import '../../../utils/screen_extensions.dart';
import '../../../theme/extensions/context_extensions.dart';
import '../../buttons/buttons.dart';

class ErrorDialog extends StatelessWidget {
  const ErrorDialog({
    super.key,
    this.title,
    required this.message,
    required this.okText,
  });

  final String? title;
  final String message;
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
          Icon(Icons.error_outline, size: 56.fontSize, color: scheme.error),
          SizedBox(height: AppSpacing.lg),
          if (title != null) ...[
            Text(title!, style: textTheme.titleLarge, textAlign: .center),
            SizedBox(height: AppSpacing.md),
          ],
          Text(
            message,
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
