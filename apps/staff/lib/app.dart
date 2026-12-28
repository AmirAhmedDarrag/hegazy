import 'package:app_chucker/app_chucker.dart';

import 'dart:async';

import 'package:flutter/material.dart';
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
import 'core/overlays/toast_manager.dart';

import 'core/settings/app_settings_cubit.dart';
import 'core/storage/secure_data_storage.dart';
import 'core/theme/themes/app_theme.dart';
import 'core/theme/theme_context.dart';
import 'features/session/presentation/cubits/session_cubit.dart';
import 'features/session/presentation/widgets/app_connection_bar.dart';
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

class _AppState extends State<App> {
  late final void Function() _logoutSub;
  late final _session = getIt<SessionCubit>();
  late final AppLifecycleListener _lifecycle;

  /// The screen the connection last led to.
  String? _place;

  @override
  void initState() {
    super.initState();
    _logoutSub = () async {
      await getIt<SecureDataStorage>().setAccessToken(null);
    };
    getIt<AuthEventBus>().onLogoutRequired.listen((_) => _logoutSub());
    _lifecycle = AppLifecycleListener(onShow: _session.wake);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppChucker.instance.handleColdStartNotificationTap();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_session.close());
    super.dispose();
  }

  /// Opens the screen that [link] calls for, once.
  void _follow(LinkState link) {
    final place = switch (link) {
      LinkState(stage: LinkStage.starting) => null,
      LinkState(stage: LinkStage.unpaired) => Routes.pair,
      LinkState(stage: LinkStage.cancelled || LinkStage.versions) ||
      LinkState(locked: true) => Routes.waiting,
      // Losing the connection leaves people where they are.
      LinkState(user: _?) => Routes.home,
      LinkState(isOnline: true) => Routes.signIn,
      _ => _place == Routes.signIn ? _place : Routes.waiting,
    };
    if (place == null || place == _place) return;
    _place = place;
    AppNavigation.go(place);
  }

  void _tell(Settled settled) {
    final toasts = getIt<ToastManager>();
    settled.recorded
        ? toasts.showSuccess(
            l10n.settledRecorded(settled.what),
            autoDismiss: false,
          )
        : toasts.showError(l10n.settledNot(settled.what), autoDismiss: false);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<AppSettingsCubit>()..init()),
        BlocProvider.value(value: _session),
      ],
      child: BlocListener<SessionCubit, SessionState>(
        listener: (context, state) {
          if (state is SettledState) _tell(state.settled);
          _follow(state.link);
        },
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
          return switch (state.link.color) {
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
            return AppConnectionBar(child: child ?? const SizedBox.shrink());
          },
        );
      },
    );
  }
}
