import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// App bar for Chucker screens: [ColorScheme.primary] background, white title & icons.
class ChuckerAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ChuckerAppBar({
    super.key,
    required this.title,
    this.actions,
    this.automaticallyImplyLeading = true,
  });

  final String title;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    const onPrimary = Colors.white;

    return AppBar(
      automaticallyImplyLeading: automaticallyImplyLeading,
      backgroundColor: primary,
      foregroundColor: onPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: const IconThemeData(color: onPrimary),
      actionsIconTheme: const IconThemeData(color: onPrimary),
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: onPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: actions,
    );
  }
}
