import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_info.dart';

class AuthRepository {
  AuthRepository(this._supabase);

  final SupabaseClient _supabase;

  Session? get currentSession => _supabase.auth.currentSession;

  Stream<AuthState> authStateChanges() => _supabase.auth.onAuthStateChange;

  Future<void> signIn({required String email, required String password}) async {
    await _supabase.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    await _ensureApprovedMember();
  }

  Future<void> _ensureApprovedMember() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw const AuthException('لاگ ان سیشن دستیاب نہیں ہے۔');
    }

    final profile = await _supabase
        .from('profiles')
        .select('id, role')
        .eq('id', user.id)
        .maybeSingle();
    if (profile == null) {
      await _supabase.auth.signOut();
      throw const AuthException(
        'یہ اکاؤنٹ منظور شدہ ممبران کی فہرست میں نہیں ہے۔',
      );
    }
  }

  Future<void> resetPassword({required String email}) async {
    await _supabase.auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: kPasswordResetRedirectUrl,
    );
  }

  Future<void> updatePassword({required String password}) async {
    await _supabase.auth.updateUser(UserAttributes(password: password));
  }

  Future<void> signOut() => _supabase.auth.signOut();
}
