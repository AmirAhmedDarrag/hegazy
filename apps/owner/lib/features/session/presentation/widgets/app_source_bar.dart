import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fonkhana_link/fonkhana_link.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../../../../core/theme/tokens/semantic_colors.dart';
import '../../../../core/utils/screen_extensions.dart';
import '../../../../core/widgets/loaders/app_loader.dart';
import '../../../shop/presentation/words/shop_words.dart';
import '../cubits/session_cubit.dart';

/// Says above every screen where the records come from and how old they are.
class AppSourceBar extends StatelessWidget {
  /// Constructor & Data ########################################################
  const AppSourceBar({super.key, required this.child});

  final Widget child;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>();
    final watch = session.state.watch;
    final shown = watch.hasRecords && watch.link.stage != LinkStage.cancelled;
    return Column(
      children: [
        if (shown) _bar(context, session),
        Expanded(
          // Keeps its place, so the open screen is not lost with the bar.
          key: const ValueKey('app'),
          child: MediaQuery.removePadding(
            context: context,
            removeTop: shown,
            // Its own part, or a screen reader loses the bar to the routes.
            child: Semantics(container: true, child: child),
          ),
        ),
      ],
    );
  }

  Widget _bar(BuildContext context, SessionCubit session) {
    final watch = session.state.watch;
    final problem = watch.isLive ? null : _problem(watch);
    final colors = context.colorScheme;
    final (ground, ink) = watch.isLive
        ? (SemanticColors.success, SemanticColors.onDark)
        : problem != null
        ? (colors.error, colors.onError)
        : (colors.inverseSurface, colors.onInverseSurface);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        color: ground,
        child: InkWell(
          onTap: watch.isLive ? null : () => unawaited(_refresh(session)),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: AppPaddings.hLgVMd,
              child: Row(
                spacing: AppSpacing.md,
                children: [
                  Icon(
                    watch.isLive
                        ? Icons.storefront_outlined
                        : problem == null
                        ? Icons.cloud_done_outlined
                        : Icons.cloud_off_outlined,
                    color: ink,
                    size: 20.radius,
                  ),
                  Expanded(
                    child: Text(
                      [_source(watch, problem), ?problem].join('\n'),
                      style: context.textTheme.bodySmall?.copyWith(color: ink),
                    ),
                  ),
                  if (!watch.isLive)
                    if (watch.isFetching)
                      AppLoader(color: ink, size: 18.radius)
                    else
                      Icon(
                        Icons.refresh,
                        color: ink,
                        size: 20.radius,
                        semanticLabel: l10n.watchRefresh,
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _source(WatchState watch, String? problem) {
    if (watch.isLive) return l10n.watchLive;
    final at = wordsForTime(watch.copyAt!);
    return problem == null ? l10n.watchDrive(at) : l10n.watchKept(at);
  }

  /// Why the copy may be old; null when it is the newest there is.
  static String? _problem(WatchState watch) => switch (watch.problem) {
    null => null,
    final problem => wordsForWatch(problem),
  };

  /// Event Handlers & UI Logic #################################################
  static Future<void> _refresh(SessionCubit session) async {
    await session.wake();
    await session.refresh();
  }
}
