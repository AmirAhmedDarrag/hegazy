import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fonkhana_design/fonkhana_design.dart';

import '../../../../core/base/base_screen.dart';
import '../../../../core/base/base_state.dart';
import '../../../../core/base/screen_options.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/utils/screen_extensions.dart';
import '../../../../core/widgets/buttons/buttons.dart';
import '../../../../core/widgets/form_fields/app_text_field.dart';
import '../cubits/entry_cubit.dart';
import '../cubits/session_cubit.dart';

/// The same name and password as on the computer.
class SignInScreen extends BaseScreen<EntryCubit, BaseState> {
  /// Constructor & Data ########################################################
  const SignInScreen({super.key});

  @override
  ScreenOptions get screenOptions =>
      const ScreenOptions(showAppBar: false, resizeToAvoidBottomInset: true);

  /// Build Methods #############################################################
  @override
  Widget buildBody(BuildContext context) {
    final cubit = context.read<EntryCubit>();
    final link = context.watch<SessionCubit>().link;
    return SafeArea(
      child: SingleChildScrollView(
        padding: AppPaddings.allXl,
        child: Column(
          crossAxisAlignment: .stretch,
          spacing: AppSpacing.lg,
          children: [
            Center(
              child: FonkhanaMark(size: 96.radius, style: MarkStyle.staff),
            ),
            Text(
              link.shop.isEmpty ? l10n.appTitle : link.shop,
              style: context.textTheme.headlineSmall,
              textAlign: .center,
            ),
            Text(
              link.isOnline ? l10n.signInHint : l10n.connectSearching,
              textAlign: .center,
            ),
            AppTextField(
              hintText: l10n.signInUsername,
              controller: cubit.username,
            ),
            AppTextField(
              hintText: l10n.signInPassword,
              controller: cubit.password,
              obscureText: true,
            ),
            BlocBuilder<EntryCubit, BaseState>(
              builder: (context, state) => AppButton(
                label: l10n.signInEnter,
                isLoading: state is LoadingState,
                onPressed: cubit.signIn,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
