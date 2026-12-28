import 'package:flutter/material.dart';

import '../../../../core/theme/extensions/context_extensions.dart';
import '../../domain/customer.dart';
import 'license_words.dart';

class CustomerItemWidget extends StatelessWidget {
  /// Constructor & Data ########################################################
  const CustomerItemWidget({
    super.key,
    required this.customer,
    required this.onTap,
  });

  final Customer customer;
  final VoidCallback onTap;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) {
    final license = customer.current;
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(customer.name, style: context.textTheme.titleMedium),
        subtitle: license == null ? null : Text(licenseEnd(license)),
        trailing: license == null
            ? null
            : Text(
                licenseLeft(license),
                style: context.textTheme.labelLarge?.copyWith(
                  color: licenseIsOver(license)
                      ? context.colorScheme.error
                      : context.colorScheme.primary,
                ),
              ),
      ),
    );
  }
}
