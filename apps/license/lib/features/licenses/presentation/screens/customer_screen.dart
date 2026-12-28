import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/material.dart';

import '../../../../core/base/base_screen.dart';
import '../../../../core/base/base_state.dart';
import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/paddings.dart';
import '../../../../core/theme/foundations/spacing.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/overlays/toast_manager.dart';
import '../../../../core/widgets/app_list_view.dart';
import '../../../../core/widgets/buttons/app_outlined_button.dart';
import '../../domain/customer.dart';
import '../cubits/customers_cubit.dart';
import '../widgets/license_words.dart';

/// One customer: the code to send now, and those sent before.
class CustomerScreen extends BaseScreen<CustomersCubit, BaseState> {
  /// Constructor & Data ########################################################
  const CustomerScreen({super.key, required this.customer});

  final Customer customer;

  @override
  ScreenOptions get screenOptions => ScreenOptions(title: customer.name);

  /// Build Methods #############################################################
  @override
  Widget buildBody(BuildContext context) => AppListView.separated(
    padding: AppPaddings.allLg,
    itemCount: customer.licenses.length,
    separatorBuilder: (_, _) => SizedBox(height: AppSpacing.md),
    itemBuilder: (context, i) => i == 0
        ? _current(context, customer.licenses.first)
        : _older(context, customer.licenses[i]),
  );

  Widget _current(BuildContext context, IssuedLicense issued) => Card(
    child: Padding(
      padding: AppPaddings.allLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(l10n.licenseCodeReady, style: context.textTheme.titleLarge),
          Text(
            '${licenseTypeName(issued.license.type)} · '
            '${licenseEnd(issued.license)}',
            style: context.textTheme.bodyLarge,
          ),
          if (customer.phone.isNotEmpty)
            Text(customer.phone, style: context.textTheme.bodyLarge),
          Text(
            issued.code,
            textDirection: TextDirection.ltr,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall,
          ),
          AppButton.iconLeading(
            label: l10n.licenseShare,
            icon: Icons.send,
            onPressed: () => _share(context, issued.code),
          ),
          AppOutlinedButton(
            label: l10n.licenseCopy,
            onPressed: () => _copy(issued.code),
          ),
        ],
      ),
    ),
  );

  Widget _older(BuildContext context, IssuedLicense issued) => ListTile(
    title: Text(licenseTypeName(issued.license.type)),
    subtitle: Text(licenseEnd(issued.license)),
    trailing: Text(licenseDay(issued.license.issuedAt)),
  );

  @override
  Widget buildBottomBar(BuildContext context) => SafeArea(
    child: Padding(
      padding: AppPaddings.allLg,
      child: AppButton(
        label: l10n.licenseRenew,
        onPressed: () =>
            AppNavigation.pushReplacement<void>(Routes.issue, extra: customer),
      ),
    ),
  );

  /// Event Handlers & UI Logic #################################################
  Future<void> _copy(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    getIt<ToastManager>().showSuccess(l10n.licenseCopied);
  }

  void _share(BuildContext context, String code) {
    final box = context.findRenderObject()! as RenderBox;
    SharePlus.instance.share(
      ShareParams(
        text: code,
        sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }
}
