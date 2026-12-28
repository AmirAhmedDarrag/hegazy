import 'package:flutter/material.dart';

/// Options for [BaseScreen].
///
/// Centralises common screen settings:
/// - AppBar visibility, title, colors
/// - Status bar style
/// - Scaffold behaviour (resize, extend body, etc.)
///
/// ```dart
/// @override
/// ScreenOptions get screenOptions => const ScreenOptions(
///   showAppBar: true,
///   title: 'Profile',
/// );
/// ```
class ScreenOptions {
  final bool showAppBar;
  final String? title;
  final Color? appBarColor;
  final Color? titleColor;
  final double appBarElevation;
  final double? toolbarHeight;
  final bool transparentAppBar;
  final bool statusBarIconsWhite;
  final bool resizeToAvoidBottomInset;
  final bool extendedBody;
  final bool centerTitle;

  /// Horizontal gap before the title. `null` → [NavigationToolbar.kMiddleSpacing] (16).
  final double? titleSpacing;
  final Color? backBtnColor;

  /// When true and the route can pop, shows a close icon instead of back.
  final bool leadingAsClose;

  const ScreenOptions({
    this.showAppBar = true,
    this.title,
    this.appBarColor,
    this.titleColor,
    this.appBarElevation = 0,
    this.toolbarHeight,
    this.transparentAppBar = false,
    this.statusBarIconsWhite = false,
    this.resizeToAvoidBottomInset = false,
    this.extendedBody = false,
    this.centerTitle = false,
    this.titleSpacing,
    this.backBtnColor,
    this.leadingAsClose = false,
  });
}
