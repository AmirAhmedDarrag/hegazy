import 'package:flutter/material.dart';

import '../../../theme/foundations/foundations.dart';
import '../../../utils/screen_extensions.dart';
import '../../../theme/extensions/context_extensions.dart';
import '../../buttons/buttons.dart';

class SuccessSheet extends StatelessWidget {
  const SuccessSheet({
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
              SizedBox(height: AppSpacing.lg),
            ],
            Icon(
              Icons.check_circle_outline,
              size: 48.fontSize,
              color: scheme.secondary,
            ),
            SizedBox(height: AppSpacing.lg),
            if (message != null)
              Text(
                message!,
                style: textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: .center,
              ),
            SizedBox(height: AppSpacing.xl),
            AppButton(
              label: okText,
              onPressed: () => Navigator.of(context).pop(),
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }
}
