import 'package:hegazy_license/features/splash/splash.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../di/injection.dart';
import '../utils/app_context.dart';
import 'page_transitions.dart';
import 'routes.dart';

/// GoRouter configuration.
///
/// All route → screen mappings live here.
/// Each route provides its Cubit via [BlocProvider].
///
/// The router uses [AppContext.navigatorKey] so that [AppNavigation]
/// and any code that needs a global [BuildContext] works correctly.
///
/// ```dart
/// MaterialApp.router(routerConfig: AppRouter.router)
/// ```
class AppRouter {
  AppRouter._();

  static GoRouter? _router;

  static GoRouter get router {
    _router ??= _create();
    return _router!;
  }

  static GoRouter _create() {
    return GoRouter(
      navigatorKey: AppContext.navigatorKey,
      initialLocation: Routes.splash,
      routes: [
        GoRoute(
          path: Routes.splash,
          pageBuilder: (context, state) => NavPage.build(
            state: state,
            child: BlocProvider(
              create: (_) => getIt<SplashCubit>(),
              child: const SplashScreen(),
            ),
          ),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(child: Text('Route not found: ${state.error}')),
      ),
    );
  }

  /// Force-recreate the router (rarely needed).
  static void refresh() => _router = _create();
}
