import 'package:flutter/material.dart';
import 'package:app_loaders/app_loaders.dart';

/// Compact spinner for headers / footers ([AppLoaders.threeArchedCircle]).
class SwipeRefreshLoader extends StatelessWidget {
  const SwipeRefreshLoader({super.key, this.color, this.size = 28});

  final Color? color;

  /// Diameter in logical pixels.
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: size,
      height: size,
      child: AppLoaders.threeArchedCircle(color: c, size: size),
    );
  }
}
