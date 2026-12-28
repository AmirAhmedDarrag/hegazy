import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../utils/app_context.dart';

/// Thin wrapper over path-based GoRouter navigation.
class AppNavigation {
  AppNavigation._();

  static GoRouter? _router(BuildContext? context) {
    final ctx = context ?? AppContext.get();
    return ctx != null ? GoRouter.maybeOf(ctx) : null;
  }

  /// Whether there are at least two routes (can pop).
  ///
  /// ```dart
  /// if (AppNavigation.canPop()) AppNavigation.pop();
  /// ```
  static bool canPop([BuildContext? context]) =>
      _router(context)?.canPop() ?? false;

  /// Navigate to location (clears stack).
  static void go(String location, {Object? extra, BuildContext? context}) {
    _router(context)?.go(location, extra: extra);
  }

  /// Restore route state (e.g. after process death).
  ///
  /// ```dart
  /// AppNavigation.restore(savedMatchList);
  /// ```
  static void restore(RouteMatchList matchList, [BuildContext? context]) {
    final r = _router(context);
    if (r != null) r.restore(matchList);
  }

  /// Push location onto stack. Returns result when route pops.
  ///
  /// ```dart
  /// AppNavigation.push(Routes.profile, extra: {'userId': 123});
  /// final confirmed = await AppNavigation.push<bool>(Routes.confirm);
  /// if (confirmed == true) { ... }
  /// ```
  static Future<T?> push<T extends Object?>(
    String location, {
    Object? extra,
    BuildContext? context,
  }) async {
    final r = _router(context);
    if (r == null) return null;
    return r.push<T>(location, extra: extra);
  }

  /// Replace top route with new one (new page key).
  ///
  /// ```dart
  /// AppNavigation.pushReplacement(Routes.login, extra: {'reason': 'session_expired'});
  /// ```
  static Future<T?> pushReplacement<T extends Object?>(
    String location, {
    Object? extra,
    BuildContext? context,
  }) async {
    final r = _router(context);
    if (r == null) return null;
    return r.pushReplacement<T>(location, extra: extra);
  }

  /// Replace top route but keep same page key (no animation).
  ///
  /// ```dart
  /// AppNavigation.replace(Routes.settings);
  /// ```
  static Future<T?> replace<T extends Object?>(
    String location, {
    Object? extra,
    BuildContext? context,
  }) async {
    final r = _router(context);
    if (r == null) return null;
    return r.replace<T>(location, extra: extra);
  }

  /// Pop top route. Pass [result] so caller's [push] completes.
  ///
  /// ```dart
  /// AppNavigation.pop();
  /// AppNavigation.pop(selectedItem);
  /// ```
  static void pop<T extends Object?>([T? result, BuildContext? context]) {
    final r = _router(context);
    if (r != null && r.canPop()) r.pop<T>(result);
  }

  /// As [pop], but a screen with a [PopScope] may refuse.
  static Future<void> maybePop([BuildContext? context]) async {
    final ctx = context ?? AppContext.get();
    if (ctx != null) await Navigator.of(ctx).maybePop();
  }

  /// Notify route listeners (e.g. after auth state change).
  ///
  /// ```dart
  /// AppNavigation.refresh();
  /// ```
  static void refresh([BuildContext? context]) {
    _router(context)?.refresh();
  }
}
