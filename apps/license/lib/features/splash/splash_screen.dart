import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/base/base_screen.dart';
import '../../core/base/base_state.dart';
import '../../core/base/screen_options.dart';
import '../../core/localization/app_l10n.dart';
import '../../core/navigation/app_navigation.dart';
import '../../core/navigation/routes.dart';

import '../../core/theme/extensions/context_extensions.dart';
import '../../core/theme/tokens/semantic_colors.dart';
import '../../core/utils/screen_extensions.dart';
import '../../core/widgets/loaders/app_loader.dart';
import 'package:fonkhana_design/fonkhana_design.dart';
import 'splash_cubit.dart';

/// Splash screen — first screen shown on app launch.
class SplashScreen extends BaseScreen<SplashCubit, BaseState> {
  const SplashScreen({super.key});

  /// Constructor & Data #######################################################
  @override
  ScreenOptions get screenOptions =>
      const ScreenOptions(showAppBar: false, statusBarIconsWhite: true);

  /// Lifecycle Methods ########################################################
  @override
  void onInit(BuildContext context) {
    super.onInit(context);
    context.read<SplashCubit>().runSplash();
  }

  /// Build Methods ############################################################
  @override
  Widget buildBody(BuildContext context) {
    return BlocListener<SplashCubit, BaseState>(
      listenWhen: (previous, current) => current is LoadedState,
      listener: (context, state) {
        AppNavigation.go(
          context.read<SplashCubit>().hasKey ? Routes.unlock : Routes.setup,
        );
      },
      child: BlocBuilder<SplashCubit, BaseState>(
        builder: (context, state) {
          final showLoader = state is LoadingState;

          return Container(
            decoration: BoxDecoration(gradient: context.gradients.splash),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 24.height,
                children: [
                  FonkhanaMark(size: 112.radius, style: MarkStyle.license),
                  Text(
                    l10n.appTitle,
                    style: context.textStyles.displayLargePrimary.copyWith(
                      color: SemanticColors.onDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    l10n.appSubtitle,
                    style: context.textTheme.bodyLarge?.copyWith(
                      color: SemanticColors.onDark,
                    ),
                  ),
                  if (showLoader)
                    AppLoader(color: SemanticColors.onDark, size: 32.radius),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
