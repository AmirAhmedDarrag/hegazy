import 'package:fonkhana_design/fonkhana_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
import '../../../../core/utils/screen_extensions.dart';
import '../../../../core/utils/validation_utils.dart';
import '../../../../core/widgets/form_fields/app_text_field.dart';
import '../cubits/access_cubit.dart';

/// Opens the app with its password.
class UnlockScreen extends BaseScreen<AccessCubit, BaseState> {
  /// Constructor & Data ########################################################
  const UnlockScreen({super.key});

  static final _form = GlobalKey<FormState>();

  @override
  ScreenOptions get screenOptions =>
      const ScreenOptions(showAppBar: false, resizeToAvoidBottomInset: true);

  /// Build Methods #############################################################
  @override
  Widget buildBody(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: AppPaddings.allXl,
      child: Form(
        key: _form,
        child: Column(
          spacing: AppSpacing.xl,
          children: [
            FonkhanaMark(size: 96.radius, style: MarkStyle.license),
            Text(l10n.appTitle, style: context.textTheme.headlineSmall),
            AppTextField(
              hintText: l10n.password,
              obscureText: true,
              validator: ValidationUtils.validatePassword,
              onSaved: (value) => context.read<AccessCubit>().unlock(value!),
            ),
            BlocBuilder<AccessCubit, BaseState>(
              builder: (context, state) => AppButton(
                label: l10n.licenseUnlock,
                width: double.infinity,
                isLoading: state is LoadingState,
                onPressed: _submit,
              ),
            ),
            TextButton(
              onPressed: () => AppNavigation.push<void>(Routes.setup),
              child: Text(l10n.licenseForgot),
            ),
          ],
        ),
      ),
    ),
  );

  /// Event Handlers & UI Logic #################################################
  void _submit() {
    final form = _form.currentState!;
    if (form.validate()) form.save();
  }

  @override
  void onBlocStateChanged(BuildContext context, BaseState state) {
    if (state is LoadedState) AppNavigation.go(Routes.customers);
  }
}
