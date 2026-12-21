/// Build-time configuration.
///
/// Values come from `--dart-define`, so no keys are stored in the repository.
class AppConfig {
  const AppConfig._();

  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get hasSupabase {
    if (supabaseUrl.isEmpty || supabasePublishableKey.isEmpty) return false;
    // A placeholder or malformed key should not be sent to Supabase.
    return supabasePublishableKey.startsWith('sb_publishable_') ||
        supabasePublishableKey.startsWith('eyJ');
  }
}
