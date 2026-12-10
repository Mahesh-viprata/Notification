/// Build-time environment configuration passed via `--dart-define-from-file=.env`.
///
/// SECURITY: Only public/publishable Master Supabase values are allowed here.
/// Never bundle `service_role` keys or admin secrets in the mobile binary.
abstract final class AppEnv {
  static const String masterSupabaseUrl = String.fromEnvironment(
    'MASTER_SUPABASE_URL',
  );

  static const String masterSupabaseAnonKey = String.fromEnvironment(
    'MASTER_SUPABASE_ANON_KEY',
  );

  static const String appEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'production',
  );

  static const String appBuild = String.fromEnvironment(
    'APP_BUILD',
    defaultValue: '1.0.0',
  );

  static bool get isMasterConfigured =>
      masterSupabaseUrl.trim().isNotEmpty &&
      masterSupabaseAnonKey.trim().isNotEmpty;

  static String get normalizedMasterUrl =>
      masterSupabaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
}
