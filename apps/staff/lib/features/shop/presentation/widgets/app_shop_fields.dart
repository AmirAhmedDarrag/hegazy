import 'package:flutter/material.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/foundations/spacing.dart';
import '../../../../core/widgets/form_fields/app_text_field.dart';
import '../cubits/shop_cubit.dart';
import 'app_amount.dart';

/// An amount in pounds.
class AppPoundsField extends StatelessWidget {
  /// Constructor & Data ########################################################
  const AppPoundsField(this.controller, this.label, {super.key});

  final TextEditingController controller;
  final String label;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) => AppTextField(
    controller: controller,
    hintText: '0',
    labelText: label,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(suffixText: l10n.shopPound),
  );
}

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

/// Who will pay later.
class AppCustomerFields extends StatelessWidget {
  /// Constructor & Data ########################################################
  const AppCustomerFields(this.choice, {super.key});

  final CustomerChoice choice;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    spacing: AppSpacing.sm,
    children: [
      AppTextField(
        controller: choice.customerName,
        hintText: l10n.customerName,
        labelText: l10n.customerName,
        onChanged: (_) => choice.customerTyped(),
      ),
      for (final c in choice.suggested)
        ListTile(
          key: ValueKey('option ${c.id}'),
          dense: true,
          title: Text(c.name),
          subtitle: c.phone == null ? null : Text(c.phone!),
          trailing: AppAmount(c.owed),
          onTap: () => choice.chooseCustomer(c),
        ),
      AppTextField(
        controller: choice.customerPhone,
        hintText: l10n.customerPhone,
        labelText: l10n.customerPhone,
        keyboardType: TextInputType.phone,
        onChanged: (_) => choice.customerTyped(),
      ),
    ],
  );
}
