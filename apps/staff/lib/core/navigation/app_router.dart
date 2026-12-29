import 'package:fonkhana_staff/features/splash/splash.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../di/injection.dart';
import '../utils/app_context.dart';
import 'package:fonkhana_data/fonkhana_data.dart';
import '../base/base_cubit.dart';
import '../base/base_state.dart';
import '../../features/home/presentation/cubits/send_cubit.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/credit/presentation/cubits/credit_cubit.dart';
import '../../features/credit/presentation/cubits/customer_cubit.dart';
import '../../features/credit/presentation/screens/credit_screen.dart';
import '../../features/credit/presentation/screens/customer_screen.dart';
import '../../features/products/domain/product_form.dart';
import '../../features/products/presentation/cubits/products_cubit.dart';
import '../../features/products/presentation/cubits/product_form_cubit.dart';
import '../../features/products/presentation/cubits/product_cubit.dart';
import '../../features/products/presentation/screens/product_screen.dart';
import '../../features/products/presentation/screens/products_screen.dart';
import '../../features/products/presentation/screens/product_form_screen.dart';
import '../../features/sales/presentation/cubits/sales_cubit.dart';
import '../../features/sales/presentation/cubits/sale_cubit.dart';
import '../../features/sales/presentation/cubits/sell_cubit.dart';
import '../../features/sales/presentation/screens/sell_screen.dart';
import '../../features/sales/presentation/screens/sale_screen.dart';
import '../../features/sales/presentation/screens/sales_screen.dart';
import '../../features/repairs/domain/repair_form.dart';
import '../../features/repairs/presentation/cubits/repair_cubit.dart';
import '../../features/repairs/presentation/cubits/repair_form_cubit.dart';
import '../../features/repairs/presentation/cubits/repairs_cubit.dart';
import '../../features/repairs/presentation/screens/repairs_screen.dart';
import '../../features/repairs/presentation/screens/repair_screen.dart';
import '../../features/repairs/presentation/screens/repair_form_screen.dart';
import '../../features/money/domain/money_group.dart';
import '../../features/money/presentation/cubits/account_cubit.dart';
import '../../features/money/presentation/cubits/accounts_cubit.dart';
import '../../features/money/presentation/screens/account_screen.dart';
import '../../features/money/presentation/screens/accounts_screen.dart';
import '../../features/days/presentation/cubits/closing_cubit.dart';
import '../../features/days/presentation/cubits/reports_cubit.dart';
import '../../features/days/presentation/cubits/closed_day_cubit.dart';
import '../../features/days/presentation/cubits/movements_cubit.dart';
import '../../features/days/presentation/screens/closing_screen.dart';
import '../../features/days/presentation/screens/reports_screen.dart';
import '../../features/days/presentation/screens/closed_day_screen.dart';
import '../../features/days/presentation/screens/movements_screen.dart';
import '../../features/session/presentation/cubits/entry_cubit.dart';
import '../../features/session/presentation/screens/scan_screen.dart';
import '../../features/session/presentation/screens/pair_screen.dart';
import '../../features/session/presentation/screens/waiting_screen.dart';
import '../../features/session/presentation/screens/sign_in_screen.dart';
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
        _route<EntryCubit, Object?>(
          Routes.pair,
          (_) => getIt<EntryCubit>(),
          (_) => const PairScreen(),
        ),
        _route<EntryCubit, Object?>(
          Routes.signIn,
          (_) => getIt<EntryCubit>(),
          (_) => const SignInScreen(),
        ),
        _route<EntryCubit, Object?>(
          Routes.waiting,
          (_) => getIt<EntryCubit>(),
          (_) => const WaitingScreen(),
        ),
        _route<EntryCubit, Object?>(
          Routes.home,
          (_) => getIt<EntryCubit>(),
          (_) => BlocProvider(
            create: (_) => getIt<SendCubit>(),
            child: const HomeScreen(),
          ),
        ),
        _route<AccountsCubit, MoneyGroup>(
          Routes.money,
          (extra) => getIt<AccountsCubit>(param1: extra),
          (extra) => AccountsScreen(group: extra),
        ),
        _route<AccountCubit, AccountRef>(
          Routes.account,
          (extra) => getIt<AccountCubit>(param1: extra),
          (extra) => AccountScreen(account: extra),
        ),
        _route<CreditCubit, Object?>(
          Routes.credit,
          (_) => getIt<CreditCubit>(),
          (_) => const CreditScreen(),
        ),
        _route<CustomerCubit, CustomerDebt>(
          Routes.customer,
          (extra) => getIt<CustomerCubit>(param1: extra),
          (extra) => CustomerScreen(customer: extra),
        ),
        _route<SalesCubit, Object?>(
          Routes.sales,
          (_) => getIt<SalesCubit>(),
          (_) => const SalesScreen(),
        ),
        _route<SellCubit, Object?>(
          Routes.sell,
          (_) => getIt<SellCubit>(),
          (_) => const SellScreen(),
        ),
        _route<SaleCubit, Sale>(
          Routes.sale,
          (extra) => getIt<SaleCubit>(param1: extra),
          (extra) => SaleScreen(number: extra.number),
        ),
        _route<ProductsCubit, Object?>(
          Routes.products,
          (_) => getIt<ProductsCubit>(),
          (_) => const ProductsScreen(),
        ),
        _route<ProductCubit, ProductRef>(
          Routes.product,
          (extra) => getIt<ProductCubit>(param1: extra),
          (extra) => ProductScreen(product: extra),
        ),
        _route<ProductFormCubit, ProductForm>(
          Routes.productForm,
          (extra) => getIt<ProductFormCubit>(param1: extra),
          (extra) => ProductFormScreen(form: extra),
        ),
        _route<RepairsCubit, Object?>(
          Routes.repairs,
          (_) => getIt<RepairsCubit>(),
          (_) => const RepairsScreen(),
        ),
        _route<RepairCubit, RepairRef>(
          Routes.repair,
          (extra) => getIt<RepairCubit>(param1: extra),
          (extra) => RepairScreen(about: extra),
        ),
        _route<RepairFormCubit, RepairForm>(
          Routes.repairForm,
          (extra) => getIt<RepairFormCubit>(param1: extra),
          (extra) => RepairFormScreen(form: extra),
        ),
        _route<MovementsCubit, Object?>(
          Routes.movements,
          (_) => getIt<MovementsCubit>(),
          (_) => const MovementsScreen(),
        ),
        _route<ClosingCubit, Object?>(
          Routes.closing,
          (_) => getIt<ClosingCubit>(),
          (_) => const ClosingScreen(),
        ),
        _route<ClosedDayCubit, ClosedDay>(
          Routes.closedDay,
          (extra) => getIt<ClosedDayCubit>(param1: extra),
          (extra) => ClosedDayScreen(day: extra),
        ),
        _route<ReportsCubit, Object?>(
          Routes.reports,
          (_) => getIt<ReportsCubit>(),
          (_) => const ReportsScreen(),
        ),
        GoRoute(
          path: Routes.scan,
          pageBuilder: (context, state) =>
              NavPage.build(state: state, child: const ScanScreen()),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(child: Text('Route not found: ${state.error}')),
      ),
    );
  }

  /// A screen with its cubit, both made from what the route was given.
  static GoRoute _route<C extends BaseCubit<BaseState>, E>(
    String path,
    C Function(E extra) cubit,
    Widget Function(E extra) screen,
  ) => GoRoute(
    path: path,
    pageBuilder: (context, state) => NavPage.build(
      state: state,
      child: BlocProvider(
        create: (_) => cubit(state.extra as E),
        child: screen(state.extra as E),
      ),
    ),
  );

  /// Force-recreate the router (rarely needed).
  static void refresh() => _router = _create();
}
