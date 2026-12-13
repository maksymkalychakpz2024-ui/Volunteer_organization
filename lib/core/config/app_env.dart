abstract final class AppEnv {
  static const String name = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'VolunteerEvent-DEV',
  );

  static const bool enableLogging = bool.fromEnvironment(
    'ENABLE_LOGGING',
    defaultValue: true,
  );

  static const bool showEnvBanner = bool.fromEnvironment(
    'SHOW_ENV_BANNER',
    defaultValue: true,
  );

  static const bool analyticsEnabled = bool.fromEnvironment(
    'ANALYTICS_ENABLED',
    defaultValue: false,
  );

  static bool get isProduction => name == 'production';

  static String get label => isProduction ? 'PROD' : 'DEV';
}
