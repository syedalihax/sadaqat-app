import 'dart:async';

import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/auth/providers/auth_providers.dart';
import '../features/auth/ui/login_screen.dart';
import 'shell_screen.dart';

class AuthRefreshNotifier extends ChangeNotifier {
  AuthRefreshNotifier(Stream<AuthState> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final refreshNotifier = AuthRefreshNotifier(
    authRepository.authStateChanges(),
  );
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final signedIn = authRepository.currentSession != null;
      final loggingIn = state.matchedLocation == '/login';

      if (!signedIn && !loggingIn) return '/login';
      if (signedIn && loggingIn) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(currentLocation: state.matchedLocation, child: child),
        routes: [
          GoRoute(
            path: '/home',
            name: 'home',
            builder: (context, state) => const PlaceholderScreen(
              title: 'Syd Ali',
              subtitle: 'Home dashboard',
            ),
          ),
          GoRoute(
            path: '/customers',
            name: 'customers',
            builder: (context, state) => const PlaceholderScreen(
              title: 'Customers',
              subtitle: 'Customer list',
            ),
          ),
          GoRoute(
            path: '/ledger',
            name: 'ledger',
            builder: (context, state) => const PlaceholderScreen(
              title: 'Khata',
              subtitle: 'Customer ledger',
            ),
          ),
          GoRoute(
            path: '/dumper',
            name: 'dumper',
            builder: (context, state) => const PlaceholderScreen(
              title: 'Dumper',
              subtitle: 'Dumper book',
            ),
          ),
          GoRoute(
            path: '/more',
            name: 'more',
            builder: (context, state) => const MoreScreen(),
          ),
        ],
      ),
    ],
  );
});
