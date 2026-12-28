import 'package:app_chucker/app_chucker.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/responsive/screen_design.dart';
import 'core/auth/auth_event_bus.dart';
import 'core/config/env_config.dart';
import 'core/di/injection.dart';
import 'core/localization/app_l10n.dart';
import 'core/navigation/app_navigation.dart';
import 'core/navigation/app_router.dart';
import 'core/navigation/routes.dart';
import 'features/licenses/domain/license_repository.dart';

import 'core/settings/app_settings_cubit.dart';
import 'core/storage/secure_data_storage.dart';
import 'core/theme/themes/app_theme.dart';
import 'core/theme/theme_context.dart';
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
  late final AppLifecycleListener _lifecycle;
  DateTime? _hiddenAt;

  static const _lockAfter = Duration(minutes: 1);

  @override
  void initState() {
    super.initState();
    _logoutSub = () async {
      await getIt<SecureDataStorage>().setAccessToken(null);
    };
    getIt<AuthEventBus>().onLogoutRequired.listen((_) => _logoutSub());
    _lifecycle = AppLifecycleListener(
      onHide: () => _hiddenAt = DateTime.now(),
      onShow: _lockIfLong,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppChucker.instance.handleColdStartNotificationTap();
    });
  }

  /// Asks for the password again after a while out of sight.
  void _lockIfLong() {
    final since = _hiddenAt;
    final repository = getIt<LicenseRepository>();
    if (since == null || !repository.isUnlocked) return;
    if (DateTime.now().difference(since) < _lockAfter) return;
    repository.lock();
    AppNavigation.go(Routes.unlock);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AppSettingsCubit>()..init(),
      child: ScreenUtilInit(
        designSize: ScreenDesign.size,
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, _) => const _AppRoot(),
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
        return MaterialApp.router(
          title: EnvConfig.appName,
          debugShowCheckedModeBanner: EnvConfig.isDev,
          theme: AppTheme.light(locale),
          darkTheme: AppTheme.dark(locale),
          themeMode: themeMode,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: AppRouter.router,
          builder: (context, child) {
            ThemeContext.setFrom(context);
            return child ?? const SizedBox.shrink();
          },
        );
      },
    );
  }
}
