import 'package:fonkhana_license/core/utils/screen_extensions.dart';
import 'package:flutter/material.dart';
import 'package:app_loaders/app_loaders.dart';

import '../../theme/extensions/context_extensions.dart';

/// Button-sized loading indicator ([AppLoaders.threeArchedCircle]).
///
/// Default color: [ColorScheme.primary]. Pass [color] to match button foreground.
///
/// See `docs/LOADERS.md` for the full loader name list and documentation GIF layout.
class AppLoader extends StatelessWidget {
  const AppLoader({super.key, this.color, this.size});

  /// Spinner color; defaults to [ColorScheme.primary].
  final Color? color;

  /// Spinner diameter in logical pixels (before [ScreenUtil] `.w`). Default 28.r.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final d = (size ?? 28).radius;
    return SizedBox(
      width: d,
      height: d,
      child: AppLoaders.threeArchedCircle(
        color: color ?? context.colorScheme.primary,
        size: d,
      ),
    );
  }
}
