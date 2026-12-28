import 'package:app_chucker/app_chucker.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fonkhana_link/fonkhana_link.dart';

import 'core/responsive/screen_design.dart';
import 'core/auth/auth_event_bus.dart';
import 'core/config/env_config.dart';
import 'core/di/injection.dart';
import 'core/localization/app_l10n.dart';
import 'core/navigation/app_navigation.dart';
import 'core/navigation/app_router.dart';
import 'core/navigation/routes.dart';

import 'core/settings/app_settings_cubit.dart';
import 'core/storage/secure_data_storage.dart';
import 'core/theme/themes/app_theme.dart';
import 'core/theme/theme_context.dart';
import 'features/lock/presentation/cubits/lock_cubit.dart';
import 'features/lock/presentation/widgets/app_lock_gate.dart';
import 'features/session/presentation/cubits/session_cubit.dart';
import 'features/session/presentation/widgets/app_source_bar.dart';
import 'l10n/app_localizations.dart';
import 'l10n/arb_key_parity_lock.dart';

/// Pins [kL10nArbKeysInSync] so dart analyze fails if ARB keys diverge (run
/// `dart run tool/l10n_arb_sync.dart` after editing .arb files).
// ignore: unused_element
const Object _l10nArbParityPinned = kL10nArbKeysInSync;

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> with WidgetsBindingObserver {
  late final void Function() _logoutSub;
  late final _session = getIt<SessionCubit>();
  late final _lock = getIt<LockCubit>();

  /// The screen the shop's state last led to.
  String? _place;

  @override
  void initState() {
    super.initState();
    _logoutSub = () async {
      await getIt<SecureDataStorage>().setAccessToken(null);
    };
    getIt<AuthEventBus>().onLogoutRequired.listen((_) => _logoutSub());
    // Before the router's own, so the back button is asked here first.
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppChucker.instance.handleColdStartNotificationTap();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_session.close());
    unawaited(_lock.close());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden) _lock.left();
    if (state == AppLifecycleState.resumed) {
      _lock.cameBack();
      unawaited(_session.wake());
    }
  }

  /// The back button does not reach the screens under the lock.
  @override
  Future<bool> didPopRoute() async {
    if (_lock.state.step == LockStep.open) return false;
    _lock.canGoBack ? _lock.back() : unawaited(SystemNavigator.pop());
    return true;
  }

  /// Opens the screen that [watch] calls for, once.
  void _follow(WatchState watch) {
    final place = switch (watch.link.stage) {
      LinkStage.starting => null,
      LinkStage.unpaired => Routes.pair,
      LinkStage.cancelled => Routes.waiting,
      _ => watch.hasRecords ? Routes.home : Routes.waiting,
    };
    if (place == null || place == _place) return;
    _place = place;
    AppNavigation.go(place);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<AppSettingsCubit>()..init()),
        BlocProvider.value(value: _session),
        BlocProvider.value(value: _lock),
      ],
      child: BlocListener<SessionCubit, SessionState>(
        listener: (context, state) => _follow(state.watch),
        child: ScreenUtilInit(
          designSize: ScreenDesign.size,
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, _) => const _AppRoot(),
        ),
      ),
    );
  }
}

/// Rebuilds only when [ThemeMode] changes — keeps rebuild scoped.
class _AppRoot extends StatelessWidget {
  const _AppRoot();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppSettingsCubit, AppSettingsState>(
      buildWhen: (prev, curr) => prev.themeMode != curr.themeMode,
      builder: (context, state) => _AppWithLocale(themeMode: state.themeMode),
    );
  }
}

/// Rebuilds only when [Locale] changes — overlays/dialogs stay open.
class _AppWithLocale extends StatelessWidget {
  const _AppWithLocale({required this.themeMode});

  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AppSettingsCubit, AppSettingsState, Locale>(
      selector: (state) => state.locale,
      builder: (context, locale) {
        AppL10n.setCurrent(lookupAppLocalizations(locale));
        final shop = context.select((SessionCubit s) {
          final state = s.state;
          return switch (state.watch.link.color) {
            final color? => Color(color),
            null => null,
          };
        });
        return MaterialApp.router(
          title: EnvConfig.appName,
          debugShowCheckedModeBanner: EnvConfig.isDev,
          theme: AppTheme.light(locale, shop: shop),
          darkTheme: AppTheme.dark(locale, shop: shop),
          themeMode: themeMode,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: AppRouter.router,
          builder: (context, child) {
            ThemeContext.setFrom(context);
            return AppLockGate(
              child: AppSourceBar(child: child ?? const SizedBox.shrink()),
            );
          },
        );
      },
    );
  }
}
