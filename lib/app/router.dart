import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_client.dart';
import '../features/auth/ui/login_screen.dart';
import 'connection_screen.dart';

String? authRedirect({
  required bool isAuthenticated,
  required String location,
}) {
  final isLoggingIn = location == '/login';

  if (!isAuthenticated && !isLoggingIn) return '/login';
  if (isAuthenticated && isLoggingIn) return '/';
  return null;
}

class AppRouter {
  AppRouter(SupabaseClient client) {
    router = GoRouter(
      initialLocation: '/login',
      redirect: (context, state) => authRedirect(
        isAuthenticated: client.auth.currentSession != null,
        location: state.matchedLocation,
      ),
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => LoginScreen(
            onLogin: (email, password) async {
              await client.auth.signInWithPassword(
                email: email,
                password: password,
              );
            },
          ),
        ),
        GoRoute(
          path: '/',
          builder: (context, state) => ConnectionScreen(
            isConfigured: true,
            onCheckConnection: checkSupabaseConnection,
            onSignOut: client.auth.signOut,
          ),
        ),
      ],
    );
    _authStateSubscription = client.auth.onAuthStateChange.listen(
      (_) => router.refresh(),
    );
  }

  late final GoRouter router;
  late final StreamSubscription<AuthState> _authStateSubscription;

  void dispose() {
    unawaited(_authStateSubscription.cancel());
    router.dispose();
  }
}
