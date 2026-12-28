import 'package:logger/logger.dart';

/// Application-wide logger.
///
/// ```dart
/// AppLogger.init();
/// AppLogger.d('Debug message');
/// AppLogger.i('Info');
/// AppLogger.w('Warning');
/// AppLogger.e('Error', error, stackTrace);
/// ```
///
class AppLogger {
  AppLogger._();

  static Logger? _logger;

  static final Map<Level, AnsiColor> _appLevelColors = {
    Level.trace: AnsiColor.fg(AnsiColor.grey(0.5)),
    Level.debug: const AnsiColor.fg(37),
    Level.info: const AnsiColor.fg(201),
    Level.warning: const AnsiColor.fg(11),
    Level.error: const AnsiColor.fg(196),
    Level.fatal: const AnsiColor.fg(129),
  };

  static PrettyPrinter _printer(Map<Level, AnsiColor> levelColors) =>
      PrettyPrinter(
        methodCount: 0,
        errorMethodCount: 8,
        lineLength: 120,
        colors: true,
        printEmojis: true,
        levelColors: levelColors,
      );

  static void init({bool enableInProduction = false}) {
    final minLevel = enableInProduction ? Level.all : Level.debug;
    _logger = Logger(printer: _printer(_appLevelColors), level: minLevel);
  }

  static void d(String msg, [dynamic e, StackTrace? s]) =>
      _logger?.d(msg, error: e, stackTrace: s);

  static void i(String msg, [dynamic e, StackTrace? s]) =>
      _logger?.i(msg, error: e, stackTrace: s);

  static void w(String msg, [dynamic e, StackTrace? s]) =>
      _logger?.w(msg, error: e, stackTrace: s);

  static void e(String msg, [dynamic e, StackTrace? s]) =>
      _logger?.e(msg, error: e, stackTrace: s);
}
