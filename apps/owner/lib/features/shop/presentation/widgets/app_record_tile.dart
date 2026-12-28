import 'package:flutter/material.dart';

import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/foundations.dart';

/// One thing in a list that opens when it is tapped.
class AppRecordTile extends StatelessWidget {
  /// Constructor & Data ########################################################
  const AppRecordTile({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) => Padding(
    padding: AppPaddings.bottomSm,
    child: ListTile(
      enabled: onTap != null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: context.colorScheme.outline),
      ),
      title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: trailing,
      onTap: onTap,
    ),
  );
}
