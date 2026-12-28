import 'package:flutter/material.dart';

import '../../theme/extensions/context_extensions.dart';
import '../../utils/screen_extensions.dart';
import 'app_loader.dart';

class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key, required this.child, required this.isLoading});

  final Widget child;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final isDark = context.theme.brightness == Brightness.dark;
    final overlayColor = isDark
        ? Colors.black.withValues(alpha: 0.30)
        : Colors.white.withValues(alpha: 0.60);

    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        IgnorePointer(
          ignoring: !isLoading,
          child: AnimatedOpacity(
            opacity: isLoading ? 1 : 0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: ColoredBox(
              color: overlayColor,
              child: Center(
                child: AppLoader(color: scheme.primary, size: 36.radius),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
