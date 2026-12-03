import 'package:supabase_flutter/supabase_flutter.dart';

/// Shared Supabase config for all Bottles Up apps.
///
/// Both apps point to the same Supabase project.
///
/// Initialization:
/// - Vendor app calls [SupabaseConfig.initialize] directly (hardcoded creds).
/// - User app initializes Supabase itself in main.dart via --dart-define,
///   then uses [SupabaseConfig.client] / [SupabaseConfig.auth] to access the instance.
class SupabaseConfig {
  // Point a build at another project (e.g. STAGING) with
  //   --dart-define=SUPABASE_URL=https://<ref>.supabase.co
  //   --dart-define=SUPABASE_ANON_KEY=<anon key>
  // With no defines the production values below are used, exactly as before.
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://hwmynlghrmtoufyrcihp.supabase.co',
  );
  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imh3bXlubGdocm10b3VmeXJjaWhwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTE2Mzc3ODAsImV4cCI6MjA2NzIxMzc4MH0.1VpevdV-ReX7w3QCoM0xaPjSywusUtrbrtFk9AsWNAw',
  );

  /// Used by the vendor app to initialize Supabase.
  /// The user app initializes Supabase in its own main.dart using --dart-define.
  static Future<void> initialize() async {
    // Newer supabase_flutter deprecates `anonKey` in favour of `publishableKey`. Both apps
    // still pass `anonKey` themselves (locked at 2.9.1 and 2.10.1), so this stays until
    // they are all moved together.
    await Supabase.initialize(
      url: url,
      // ignore: deprecated_member_use
      anonKey: anonKey,
    );
  }

  /// Access the Supabase client after initialization (works for both apps).
  static SupabaseClient get client => Supabase.instance.client;

  /// Access the auth client after initialization (works for both apps).
  static GoTrueClient get auth => Supabase.instance.client.auth;
}
