import 'dart:convert';

import 'package:flutter/services.dart';

class Env {
  const Env._();

  static const _compileSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const _compileSupabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );
  static const _compileGoogleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
  );

  static String _supabaseUrl = _compileSupabaseUrl;
  static String _supabaseAnonKey = _compileSupabaseAnonKey;
  static String _googleWebClientId = _compileGoogleWebClientId;

  static String get supabaseUrl => _supabaseUrl;
  static String get supabaseAnonKey => _supabaseAnonKey;
  static String get googleWebClientId => _googleWebClientId;

  static Future<void> load() async {
    try {
      final jsonText = await rootBundle.loadString('env.json');
      final values = jsonDecode(jsonText);
      if (values is! Map) return;

      _supabaseUrl = _compileSupabaseUrl.isNotEmpty
          ? _compileSupabaseUrl
          : values['SUPABASE_URL']?.toString().trim() ?? '';
      _supabaseAnonKey = _compileSupabaseAnonKey.isNotEmpty
          ? _compileSupabaseAnonKey
          : values['SUPABASE_ANON_KEY']?.toString().trim() ?? '';
      _googleWebClientId = _compileGoogleWebClientId.isNotEmpty
          ? _compileGoogleWebClientId
          : values['GOOGLE_WEB_CLIENT_ID']?.toString().trim() ?? '';
    } catch (_) {
      _supabaseUrl = _compileSupabaseUrl;
      _supabaseAnonKey = _compileSupabaseAnonKey;
      _googleWebClientId = _compileGoogleWebClientId;
    }
  }
}
