import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fonkhana_link/fonkhana_link.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/theme/foundations/foundations.dart';
import '../cubits/session_cubit.dart';

/// Says above every screen that the computer is not reached, so nothing can be
/// recorded.
class AppConnectionBar extends StatelessWidget {
  /// Constructor & Data ########################################################
  const AppConnectionBar({super.key, required this.child});

  final Widget child;

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) {
    final off = context.select<SessionCubit, bool>(
      (s) => s.link.stage == LinkStage.searching && s.link.user != null,
    );
    return Column(
      children: [
        if (off)
          Material(
            color: context.colorScheme.error,
            child: SafeArea(
              bottom: false,
              child: Container(
                width: double.infinity,
                padding: AppPaddings.hLgVMd,
                child: Text(
                  l10n.connectLost,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onError,
                  ),
                ),
              ),
            ),
          ),
        Expanded(
          // Keeps its place, so the open screen is not lost with the bar.
          key: const ValueKey('app'),
          child: MediaQuery.removePadding(
            context: context,
            removeTop: off,
            child: child,
          ),
        ),
      ],
    );
  }
}
