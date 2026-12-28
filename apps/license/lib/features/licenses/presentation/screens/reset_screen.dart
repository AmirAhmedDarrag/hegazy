import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fonkhana_license_format/fonkhana_license_format.dart';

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
import '../../../../core/widgets/buttons/app_outlined_button.dart';
import '../../../../core/widgets/form_fields/app_text_field.dart';
import '../cubits/reset_cubit.dart';
import '../widgets/code_actions_widget.dart';

/// Answers a shop's admin who forgot how to sign in.
class ResetScreen extends BaseScreen<ResetCubit, BaseState> {
  /// Constructor & Data ########################################################
  const ResetScreen({super.key});

  @override
  ScreenOptions get screenOptions =>
      ScreenOptions(title: l10n.licenseReset, resizeToAvoidBottomInset: true);

  /// Build Methods #############################################################
  @override
  Widget buildBody(BuildContext context) => SingleChildScrollView(
    padding: AppPaddings.allXl,
    child: Form(
      key: context.read<ResetCubit>().form,
      child: BlocBuilder<ResetCubit, BaseState>(
        builder: (context, state) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            Text(l10n.licenseResetHint, style: context.textTheme.bodyLarge),
            AppTextField(
              hintText: l10n.licenseResetRequest,
              controller: context.read<ResetCubit>().request,
              maxLines: 3,
              validator: _checkRequest,
            ),
            AppOutlinedButton(
              label: l10n.licenseScan,
              onPressed: () => _scan(context),
            ),
            AppButton(
              label: l10n.licenseResetMake,
              isLoading: state is LoadingState,
              onPressed: () => _submit(context),
            ),
            if (state is SuccessState<String>) ...[
              Text(
                l10n.licenseResetReady,
                style: context.textTheme.titleMedium,
              ),
              CodeActionsWidget(code: state.data),
            ],
          ],
        ),
      ),
    ),
  );

  /// Event Handlers & UI Logic #################################################
  String? _checkRequest(String? value) {
    try {
      ResetRequest.decode(value ?? '');
      return null;
    } on FormatException {
      return l10n.licenseBadReset;
    }
  }

  Future<void> _scan(BuildContext context) async {
    final code = await AppNavigation.push<String>(Routes.scan);
    if (code != null && context.mounted) {
      context.read<ResetCubit>().request.text = code;
    }
  }

  void _submit(BuildContext context) {
    final cubit = context.read<ResetCubit>();
    if (cubit.form.currentState!.validate()) cubit.answer();
  }
}
