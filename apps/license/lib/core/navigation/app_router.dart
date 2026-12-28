import 'package:fonkhana_license/features/splash/splash.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/licenses/domain/customer.dart';
import '../../features/licenses/presentation/cubits/access_cubit.dart';
import '../../features/licenses/presentation/cubits/customers_cubit.dart';
import '../../features/licenses/presentation/cubits/issue_cubit.dart';
import '../../features/licenses/presentation/cubits/reset_cubit.dart';
import '../../features/licenses/presentation/screens/customer_screen.dart';
import '../../features/licenses/presentation/screens/customers_screen.dart';
import '../../features/licenses/presentation/screens/issue_screen.dart';
import '../../features/licenses/presentation/screens/reset_screen.dart';
import '../../features/licenses/presentation/screens/scan_screen.dart';
import '../../features/licenses/presentation/screens/setup_screen.dart';
import '../../features/licenses/presentation/screens/unlock_screen.dart';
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
        GoRoute(
          path: Routes.setup,
          pageBuilder: (context, state) => NavPage.build(
            state: state,
            child: BlocProvider(
              create: (_) => getIt<AccessCubit>(),
              child: const SetupScreen(),
            ),
          ),
        ),
        GoRoute(
          path: Routes.unlock,
          pageBuilder: (context, state) => NavPage.build(
            state: state,
            child: BlocProvider(
              create: (_) => getIt<AccessCubit>(),
              child: const UnlockScreen(),
            ),
          ),
        ),
        GoRoute(
          path: Routes.customers,
          pageBuilder: (context, state) => NavPage.build(
            state: state,
            child: BlocProvider(
              create: (_) => getIt<CustomersCubit>(),
              child: const CustomersScreen(),
            ),
          ),
        ),
        GoRoute(
          path: Routes.customer,
          pageBuilder: (context, state) => NavPage.build(
            state: state,
            child: BlocProvider(
              create: (_) => getIt<CustomersCubit>(),
              child: CustomerScreen(customer: state.extra! as Customer),
            ),
          ),
        ),
        GoRoute(
          path: Routes.issue,
          pageBuilder: (context, state) => NavPage.build(
            state: state,
            child: BlocProvider(
              create: (_) => getIt<IssueCubit>(),
              child: IssueScreen(customer: state.extra as Customer?),
            ),
          ),
        ),
        GoRoute(
          path: Routes.scan,
          pageBuilder: (context, state) =>
              NavPage.build(state: state, child: const ScanScreen()),
        ),
        GoRoute(
          path: Routes.reset,
          pageBuilder: (context, state) => NavPage.build(
            state: state,
            child: BlocProvider(
              create: (_) => getIt<ResetCubit>(),
              child: const ResetScreen(),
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
