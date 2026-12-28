import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Transition types for route navigation (GetX-style).
enum PageTransitionType {
  /// Platform default (Material on Android, Cupertino on iOS).
  native,

  fade,
  slideFromRight,
  slideFromLeft,
  slideFromBottom,
  slideFromTop,
  zoom,
  cupertino,
}

/// Builds a [Page] with optional custom transition for [GoRoute.pageBuilder].
class NavPage {
  NavPage._();

  static Page<dynamic> build({
    required GoRouterState state,
    required Widget child,
    PageTransitionType transition = PageTransitionType.native,
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeInOut,
  }) {
    if (transition == PageTransitionType.native) {
      return _buildNativePage(state, child);
    }
    return CustomTransitionPage<dynamic>(
      key: state.pageKey,
      child: child,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          _buildTransition(
            transition,
            animation,
            secondaryAnimation,
            child,
            curve,
          ),
    );
  }

  static Page<dynamic> _buildNativePage(GoRouterState state, Widget child) {
    return MaterialPage<dynamic>(key: state.pageKey, child: child);
  }

  static Widget _buildTransition(
    PageTransitionType type,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
    Curve curve,
  ) {
    final curved = CurvedAnimation(parent: animation, curve: curve);

    switch (type) {
      case PageTransitionType.fade:
        return FadeTransition(opacity: curved, child: child);

      case PageTransitionType.slideFromRight:
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );

      case PageTransitionType.slideFromLeft:
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(-1, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );

      case PageTransitionType.slideFromBottom:
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );

      case PageTransitionType.slideFromTop:
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -1),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );

      case PageTransitionType.zoom:
        return ScaleTransition(scale: curved, child: child);

      case PageTransitionType.cupertino:
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
              .animate(
                CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeInOutCubic,
                ),
              ),
          child: child,
        );

      case PageTransitionType.native:
        return child;
    }
  }
}
