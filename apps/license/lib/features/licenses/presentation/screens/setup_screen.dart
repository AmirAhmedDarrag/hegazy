import 'package:file_selector/file_selector.dart';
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
import '../../../../core/utils/validation_utils.dart';
import '../../../../core/widgets/buttons/app_outlined_button.dart';
import '../../../../core/widgets/form_fields/app_text_field.dart';
import '../cubits/access_cubit.dart';

/// The first time only: takes the key file and a password for this phone.
class SetupScreen extends BaseScreen<AccessCubit, BaseState> {
  /// Constructor & Data ########################################################
  const SetupScreen({super.key});

  static final _form = GlobalKey<FormState>();
  static final _file = TextEditingController();
  static final _filePassword = TextEditingController();
  static final _newPassword = TextEditingController();

  @override
  ScreenOptions get screenOptions => ScreenOptions(
    title: l10n.licenseSetupTitle,
    resizeToAvoidBottomInset: true,
  );

  /// Build Methods #############################################################
  @override
  Widget buildBody(BuildContext context) => SingleChildScrollView(
    padding: AppPaddings.allXl,
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          Text(l10n.licenseSetupHint, style: context.textTheme.bodyLarge),
          AppOutlinedButton(
            label: l10n.licenseChooseFile,
            onPressed: _chooseFile,
          ),
          AppTextField(
            hintText: l10n.licenseKeyText,
            controller: _file,
            maxLines: 3,
            validator: ValidationUtils.validateString,
          ),
          AppTextField(
            hintText: l10n.licenseFilePassword,
            controller: _filePassword,
            obscureText: true,
            validator: ValidationUtils.validateString,
          ),
          AppTextField(
            hintText: l10n.licenseNewPassword,
            controller: _newPassword,
            obscureText: true,
            validator: ValidationUtils.validatePassword,
          ),
          BlocBuilder<AccessCubit, BaseState>(
            builder: (context, state) => AppButton(
              label: l10n.licenseStart,
              isLoading: state is LoadingState,
              onPressed: () => _submit(context),
            ),
          ),
        ],
      ),
    ),
  );

  /// Event Handlers & UI Logic #################################################
  Future<void> _chooseFile() async {
    final file = await openFile();
    // Anything large is another file.
    if (file == null || await file.length() > 5 * 1024 * 1024) return;
    try {
      _file.text = await file.readAsString();
    } on FormatException {
      _file.clear();
    }
  }

  void _submit(BuildContext context) {
    if (!_form.currentState!.validate()) return;
    context.read<AccessCubit>().importKey(
      file: _file.text,
      filePassword: _filePassword.text.trim(),
      newPassword: _newPassword.text,
    );
  }

  @override
  void onBlocStateChanged(BuildContext context, BaseState state) {
    if (state is! LoadedState) return;
    for (final field in [_file, _filePassword, _newPassword]) {
      field.clear();
    }
    AppNavigation.go(Routes.customers);
  }
}
