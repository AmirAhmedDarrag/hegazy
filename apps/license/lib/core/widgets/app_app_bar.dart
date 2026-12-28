import 'package:fonkhana_license/core/theme/extensions/context_extensions.dart';
import 'package:flutter/material.dart';

import '../base/screen_options.dart';
import '../navigation/app_navigation.dart';

/// Reusable AppBar built from [ScreenOptions].
///
/// Separated from [BaseScreen] so it can be used independently
/// or overridden per-screen.
///
/// ```dart
/// AppAppBar(options: screenOptions, actions: [...])
/// ```
class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppAppBar({
    super.key,
    required this.options,
    this.actions,
    this.bottom,
  });

  final ScreenOptions options;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize => Size.fromHeight(
    (options.toolbarHeight ?? kToolbarHeight) +
        (bottom?.preferredSize.height ?? 0),
  );

  @override
  Widget build(BuildContext context) {
    final canPop = AppNavigation.canPop(context);

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: options.transparentAppBar
          ? Colors.transparent
          : options.appBarColor,
      centerTitle: options.centerTitle,
      elevation: options.appBarElevation,
      actions: actions,
      iconTheme: IconThemeData(color: options.titleColor),
      titleSpacing: options.titleSpacing ?? NavigationToolbar.kMiddleSpacing,
      toolbarHeight: options.toolbarHeight,
      bottom: bottom,
      leading: canPop
          ? IconButton(
              icon: Icon(
                options.leadingAsClose ? Icons.close : Icons.arrow_back,
                color: options.backBtnColor ?? context.colorScheme.onPrimary,
              ),
              onPressed: () => AppNavigation.pop(null, context),
            )
          : null,
      title: options.title != null
          ? Text(
              options.title!,
              style: context.textTheme.titleLarge?.copyWith(
                color: options.titleColor ?? context.colorScheme.onPrimary,
              ),
            )
          : null,
    );
  }
}
