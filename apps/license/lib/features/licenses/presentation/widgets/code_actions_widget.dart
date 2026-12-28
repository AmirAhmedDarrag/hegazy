import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/overlays/toast_manager.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/spacing.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/buttons/app_outlined_button.dart';

/// A code to send to the customer.
class CodeActionsWidget extends StatelessWidget {
  /// Constructor & Data ########################################################
  const CodeActionsWidget({super.key, required this.code});

  final String code;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.md,
    children: [
      Text(
        code,
        textDirection: TextDirection.ltr,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        style: context.textTheme.bodySmall,
      ),
      AppButton.iconLeading(
        label: l10n.licenseShare,
        icon: Icons.send,
        onPressed: () => _share(context),
      ),
      AppOutlinedButton(label: l10n.licenseCopy, onPressed: _copy),
    ],
  );

  /// Event Handlers & UI Logic #################################################
  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: code));
    getIt<ToastManager>().showSuccess(l10n.licenseCopied);
  }

  void _share(BuildContext context) {
    final box = context.findRenderObject()! as RenderBox;
    SharePlus.instance.share(
      ShareParams(
        text: code,
        sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }
}
