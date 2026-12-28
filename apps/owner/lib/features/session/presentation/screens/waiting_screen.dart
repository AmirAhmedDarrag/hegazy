import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fonkhana_link/fonkhana_link.dart';

import '../../../../core/base/base_screen.dart';
import '../../../../core/base/base_state.dart';
import '../../../../core/base/screen_options.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/overlays/overlay_manager.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/utils/screen_extensions.dart';
import '../../../../core/widgets/buttons/buttons.dart';
import '../../../shop/presentation/words/shop_words.dart';
import '../cubits/entry_cubit.dart';
import '../cubits/session_cubit.dart';

/// Why there is nothing to show now: neither the computer nor a copy is found
/// yet, the licence ended, the admin cancelled this phone, or one side is old.
class WaitingScreen extends BaseScreen<EntryCubit, BaseState> {
  /// Constructor & Data ########################################################
  const WaitingScreen({super.key});

  @override
  ScreenOptions get screenOptions => const ScreenOptions(showAppBar: false);

  /// Build Methods #############################################################
  @override
  Widget buildBody(BuildContext context) {
    final watch = context.watch<SessionCubit>().state.watch;
    final (icon, title, body) = switch (watch.link) {
      LinkState(stage: LinkStage.cancelled) => (
        Icons.phonelink_erase,
        l10n.waitCancelledTitle,
        l10n.linkCancelled,
      ),
      LinkState(stage: LinkStage.versions) => (
        Icons.system_update,
        l10n.waitVersionsTitle,
        l10n.linkVersions,
      ),
      LinkState(locked: true) => (
        Icons.lock_outline,
        l10n.waitLockedTitle,
        l10n.linkLocked,
      ),
      _ => (
        null,
        l10n.connectSearching,
        switch (watch.problem) {
          null || WatchProblem.notSetUp => l10n.connectHint,
          final problem => wordsForWatch(problem),
        },
      ),
    };
    final isCancelled = watch.link.stage == LinkStage.cancelled;
    return SafeArea(
      child: Padding(
        padding: AppPaddings.allXl,
        child: Column(
          mainAxisAlignment: .center,
          crossAxisAlignment: .stretch,
          spacing: AppSpacing.lg,
          children: [
            if (icon == null)
              const Center(child: AppLoader())
            else
              Icon(icon, size: 64.radius, color: context.colorScheme.primary),
            Text(
              title,
              style: context.textTheme.headlineSmall,
              textAlign: .center,
            ),
            Text(body, style: context.textTheme.bodyLarge, textAlign: .center),
            if (isCancelled)
              AppButton(
                label: l10n.pairAgain,
                onPressed: context.read<EntryCubit>().forget,
              )
            else ...[
              AppOutlinedButton(
                label: l10n.watchRefresh,
                onPressed: context.read<EntryCubit>().retry,
              ),
              AppTextButton(
                label: l10n.pairAgain,
                onPressed: () => _forget(context),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Event Handlers & UI Logic #################################################
  Future<void> _forget(BuildContext context) async {
    final sure = await getIt<OverlayManager>().confirmationDialog(
      title: l10n.pairAgain,
      message: l10n.pairAgainBody,
      cancelText: l10n.shopBack,
    );
    if ((sure ?? false) && context.mounted) {
      await context.read<EntryCubit>().forget();
    }
  }
}
