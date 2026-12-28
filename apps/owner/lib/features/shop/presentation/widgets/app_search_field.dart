import 'package:flutter/material.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/foundations/spacing.dart';
import '../../../../core/widgets/form_fields/app_text_field.dart';

/// Finds by typing, or by the camera when [onScanned] is given.
class AppSearchField extends StatelessWidget {
  /// Constructor & Data ########################################################
  const AppSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.onScanned,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onScanned;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.sm,
    children: [
      Expanded(
        child: AppTextField(
          controller: controller,
          hintText: hint,
          onChanged: onChanged,
          prefix: const AppTextFieldAffix.icon(Icons.search),
        ),
      ),
      if (onScanned != null)
        IconButton.filled(
          tooltip: l10n.scanTitle,
          icon: const Icon(Icons.qr_code_scanner),
          onPressed: _scan,
        ),
    ],
  );

  /// Event Handlers & UI Logic #################################################
  Future<void> _scan() async {
    final code = await AppNavigation.push<String>(Routes.scan);
    if (code != null) onScanned?.call(code);
  }
}
