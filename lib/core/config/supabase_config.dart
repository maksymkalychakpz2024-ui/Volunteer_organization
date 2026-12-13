/// `flutter run -d chrome --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
class SupabaseConfig {
  const SupabaseConfig._();

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://noplivtabxrrcyfasbmz.supabase.co',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_2dp5fe7KWy2xD_iDne3x8Q_P3-APDIh',
  );

  static const String bucket = String.fromEnvironment(
    'SUPABASE_BUCKET',
    defaultValue: 'images',
  );

  static bool get isConfigured =>
      !url.contains('YOUR_PROJECT_REF') && !anonKey.startsWith('YOUR_');
}
