import 'package:flutter/material.dart';

/// Global navigator key for accessing [BuildContext] and [Overlay] outside the
/// widget tree. Prefer [overlay] over [Overlay.of(context)] to avoid
/// "context destroyed" issues.
///
/// ```dart
/// MaterialApp.router(
///   // pass navigatorKey to router
/// )
/// final ctx = AppContext.get();
/// final overlay = AppContext.overlay;
/// ```
class AppContext {
  AppContext._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// Returns the current [BuildContext], or `null` if not yet attached.
  static BuildContext? get() => navigatorKey.currentContext;

  /// Returns the navigator's [Overlay], or `null` if not yet attached.
  /// Use this instead of [Overlay.of(context)] to avoid context-destroyed issues.
  static OverlayState? get overlay => navigatorKey.currentState?.overlay;
}
