import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fonkhana_design/fonkhana_design.dart';

import '../../../../core/base/base_screen.dart';
import '../../../../core/base/base_state.dart';
import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/navigation/app_navigation.dart';
import '../../../../core/navigation/routes.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/utils/screen_extensions.dart';
import '../../../../core/widgets/buttons/buttons.dart';
import '../../../../core/widgets/form_fields/app_text_field.dart';
import '../cubits/entry_cubit.dart';

/// Makes this phone one of the computer's, by the QR on its screen.
class PairScreen extends BaseScreen<EntryCubit, BaseState> {
  /// Constructor & Data ########################################################
  const PairScreen({super.key});

  @override
  ScreenOptions get screenOptions =>
      const ScreenOptions(showAppBar: false, resizeToAvoidBottomInset: true);

  /// Build Methods #############################################################
  @override
  Widget buildBody(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: AppPaddings.allXl,
      child: BlocBuilder<EntryCubit, BaseState>(
        builder: (context, state) => Column(
          crossAxisAlignment: .stretch,
          spacing: AppSpacing.lg,
          children: [
            Center(
              child: FonkhanaMark(size: 96.radius, style: MarkStyle.owner),
            ),
            Text(
              l10n.pairTitle,
              style: context.textTheme.headlineSmall,
              textAlign: .center,
            ),
            for (final step in [l10n.pairStep1, l10n.pairStep2, l10n.pairStep3])
              Text(step, style: context.textTheme.bodyLarge),
            AppButton.iconLeading(
              label: l10n.pairScan,
              icon: Icons.qr_code_scanner,
              isLoading: state is LoadingState,
              onPressed: () => _scan(context),
            ),
            ExpansionTile(
              title: Text(l10n.pairNoCamera),
              childrenPadding: AppPaddings.allMd,
              children: [
                Text(l10n.pairPasteHint),
                SizedBox(height: AppSpacing.md),
                AppTextField(
                  hintText: l10n.pairCode,
                  controller: context.read<EntryCubit>().code,
                  maxLines: 3,
                ),
                SizedBox(height: AppSpacing.md),
                AppOutlinedButton(
                  label: l10n.pairUseCode,
                  onPressed: () =>
                      _pair(context, context.read<EntryCubit>().code.text),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  /// Event Handlers & UI Logic #################################################
  Future<void> _scan(BuildContext context) async {
    final code = await AppNavigation.push<String>(Routes.scan);
    if (code != null && context.mounted) _pair(context, code);
  }

  void _pair(BuildContext context, String code) =>
      context.read<EntryCubit>().pair(
        code,
        phoneName: context.theme.platform == TargetPlatform.iOS
            ? l10n.phoneIphone
            : l10n.phoneAndroid,
      );
}
