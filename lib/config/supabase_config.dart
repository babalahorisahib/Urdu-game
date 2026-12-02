/// Supabase connection settings.
///
/// You can pass values at build/run time using:
/// `flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co --dart-define=SUPABASE_ANON_KEY=xxx`
/// or replace the default placeholders below directly.
class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://ccypcswqflnjaonltped.supabase.co',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_EdVktWqscw0OnvZfjYC59w_1EljHI9y',
  );

  static bool get isConfigured =>
      url.startsWith('http') &&
      !url.contains('YOUR_SUPABASE_URL') &&
      anonKey.isNotEmpty &&
      !anonKey.contains('YOUR_SUPABASE_ANON_KEY');
}
