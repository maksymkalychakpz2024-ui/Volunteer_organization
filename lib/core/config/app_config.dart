abstract final class AppConfig {
  static const String sentryDsn = String.fromEnvironment(
    'SENTRY_DSN',
    defaultValue: 'PASTE_YOUR_SENTRY_DSN_HERE',
  );

  static bool get isSentryConfigured => sentryDsn.startsWith('https://');
}
