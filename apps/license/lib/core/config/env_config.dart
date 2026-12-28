/// Environment configuration.
///
/// All values come from --dart-define-from-file (env/dev.json or env/prod.json).
/// They are baked into the binary at build time — no .env or runtime file reading.
///
/// ─── CLI ────────────────────────────────────────────────────────────────────
/// make run-dev / make run-prod
/// make build-apk-dev / make build-apk-prod
/// make build-appbundle-dev / make build-appbundle-prod
/// make build-ios-dev / make build-ios-prod
///
/// ─── iOS from Xcode ──────────────────────────────────────────────────────────
/// Use Xcode schemes **development** / **production**.
/// Run Flutter once with the wanted flavor first: it writes the dart-defines.
///
/// ─── Usage ──────────────────────────────────────────────────────────────────
/// ```dart
/// final url = EnvConfig.baseUrl;
/// if (EnvConfig.isDev) { ... }
/// ```
class EnvConfig {
  EnvConfig._();

  static const String environment = String.fromEnvironment(
    'ENV',
    defaultValue: 'dev',
  );

  static bool get isDev => environment == 'dev';
  static bool get isProd => environment == 'prod';

  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://api.dev.example.com',
  );

  static const String baseImageUrl = String.fromEnvironment(
    'BASE_IMAGE_URL',
    defaultValue: 'https://images.dev.example.com',
  );

  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'Fonkhana License',
  );

  /// Google Maps API Key.
  /// Also injected into AndroidManifest via manifestPlaceholders (MAPS_API_KEY)
  /// and into iOS Info.plist via GMSApiKey / $(MAPS_API_KEY).
  static const String mapsApiKey = String.fromEnvironment(
    'MAPS_API_KEY',
    defaultValue: '',
  );

  /// [app_chucker] HTTP inspector (dev). `ENABLE_CHUCKER` in env/*.json as `"true"`/`"false"`.
  static bool get enableChucker {
    const raw = String.fromEnvironment('ENABLE_CHUCKER', defaultValue: 'true');
    if (raw.isEmpty) return true;
    return raw.toLowerCase() == 'true';
  }
}
