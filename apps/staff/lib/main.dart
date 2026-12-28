import 'package:app_chucker/app_chucker.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app.dart';
import 'core/config/env_config.dart';
import 'core/utils/app_logger.dart';

import 'core/utils/app_context.dart';

import 'core/di/injection.dart';
import 'core/localization/localization_service.dart';
import 'core/theme/theme_service.dart';
import 'core/base/bloc_observer.dart';

/// Entry point.
///
/// Initialization order:
/// 1. Flutter binding
/// 2. Orientation + status bar
/// 3. Logger
/// 4. [configureDependencies] (GetIt + Dio, etc.)
/// 5. [AppChucker.install] when dev + `ENABLE_CHUCKER`
/// 6. [LocalizationService.init]
/// 7. [ThemeService.init]
/// 8. BlocObserver
/// 9. runApp
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  try {
    // Logger
    AppLogger.init(enableInProduction: false);
    AppLogger.i('ENV: ${EnvConfig.environment} | URL: ${EnvConfig.baseUrl}');

    await configureDependencies();

    if (EnvConfig.isDev && EnvConfig.enableChucker) {
      await AppChucker.instance.install(
        navigatorKey: AppContext.navigatorKey,
        enabled: true,
      );
    }

    // Localization & theme (load saved prefs)
    await getIt<LocalizationService>().init();
    getIt<ThemeService>().init();

    // BlocObserver
    Bloc.observer = AppBlocObserver();

    AppLogger.i('App initialized ✓');
  } catch (e, s) {
    AppLogger.e('Initialization failed', e, s);
  }

  runApp(const App());
}
