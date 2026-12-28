import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fonkhana_design/fonkhana_design.dart';

import '../../../../core/theme/extensions/context_extensions.dart';
import '../../../../core/utils/screen_extensions.dart';
import '../cubits/lock_cubit.dart';
import 'lock_panel.dart';

/// Keeps the whole app behind the owner's number, and its screens out of the
/// pictures the phone takes of open apps.
class AppLockGate extends StatefulWidget {
  /// Constructor & Data ########################################################
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> {
  late final AppLifecycleListener _lifecycle;
  bool _isAway = false;

  /// Lifecycle Methods #########################################################
  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onInactive: () => setState(() => _isAway = true),
      onResume: () => setState(() => _isAway = false),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Build Methods #############################################################
  @override
  Widget build(BuildContext context) {
    final isLocked = context.select<LockCubit, bool>(
      (lock) => lock.state.step != LockStep.open,
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeFocus(
          excluding: isLocked,
          child: ExcludeSemantics(excluding: isLocked, child: widget.child),
        ),
        if (isLocked) const LockPanel(),
        if (_isAway)
          ColoredBox(
            color: context.colorScheme.surface,
            child: Center(
              child: FonkhanaMark(size: 96.radius, style: MarkStyle.owner),
            ),
          ),
      ],
    );
  }
}
