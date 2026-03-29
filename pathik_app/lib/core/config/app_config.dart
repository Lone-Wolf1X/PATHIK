import 'app_env.dart';

class AppConfig {
  final AppEnv env;
  final String appName;
  final String packageName;
  final String apiBaseUrl;
  final String googleMapsApiKey;
  final bool showDebugBanner;
  final bool enableLogging;
  final bool enableCrashlytics;

  const AppConfig._({
    required this.env,
    required this.appName,
    required this.packageName,
    required this.apiBaseUrl,
    required this.googleMapsApiKey,
    this.showDebugBanner = false,
    this.enableLogging = false,
    this.enableCrashlytics = false,
  });

  // ── Dev ────────────────────────────────────────────────────────────────────
  static const AppConfig dev = AppConfig._(
    env: AppEnv.dev,
    appName: 'Pathik Dev',
    packageName: 'com.pathik.app.dev',
    apiBaseUrl: 'https://dev-api.pathik.app',
    googleMapsApiKey: 'YOUR_DEV_GOOGLE_MAPS_KEY',
    showDebugBanner: true,
    enableLogging: true,
    enableCrashlytics: false,
  );

  // ── Beta ───────────────────────────────────────────────────────────────────
  static const AppConfig beta = AppConfig._(
    env: AppEnv.beta,
    appName: 'Pathik Beta',
    packageName: 'com.pathik.app.beta',
    apiBaseUrl: 'https://beta-api.pathik.app',
    googleMapsApiKey: 'YOUR_BETA_GOOGLE_MAPS_KEY',
    showDebugBanner: false,
    enableLogging: true,
    enableCrashlytics: true,
  );

  // ── Prod ───────────────────────────────────────────────────────────────────
  static const AppConfig prod = AppConfig._(
    env: AppEnv.prod,
    appName: 'Pathik',
    packageName: 'com.pathik.app',
    apiBaseUrl: 'https://api.pathik.app',
    googleMapsApiKey: 'YOUR_PROD_GOOGLE_MAPS_KEY',
    showDebugBanner: false,
    enableLogging: false,
    enableCrashlytics: true,
  );

  // ── Global accessor ────────────────────────────────────────────────────────
  static late AppConfig _instance;

  static AppConfig get instance => _instance;

  static void setInstance(AppConfig config) {
    _instance = config;
  }

  @override
  String toString() => 'AppConfig(env: ${env.name}, app: $appName)';
}
