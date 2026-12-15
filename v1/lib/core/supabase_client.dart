import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

bool get isSupabaseConfigured {
  final uri = Uri.tryParse(supabaseUrl);
  return uri != null &&
      uri.scheme == 'https' &&
      uri.host.isNotEmpty &&
      supabaseAnonKey.trim().isNotEmpty;
}

Future<void> initializeSupabase() async {
  if (!isSupabaseConfigured) return;

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseAnonKey,
  );
}

Future<void> checkSupabaseConnection() async {
  await Supabase.instance.client.from('profiles').select('id').limit(0);
}
