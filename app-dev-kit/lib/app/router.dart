import 'dart:async';

import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/auth/providers/auth_providers.dart';
import '../features/auth/ui/login_screen.dart';
import '../features/auth/ui/password_reset_screen.dart';
import '../features/auth/ui/app_lock_screen.dart';
import '../features/backup/ui/csv_backup_screen.dart';
import '../features/customers/ui/customer_account_screen.dart';
import '../features/customers/ui/customer_archive_screen.dart';
import '../features/customers/ui/customer_form_screen.dart';
import '../features/customers/ui/customer_list_screen.dart';
import '../features/customers/ui/customer_khata_history_screen.dart';
import '../features/bills/ui/bill_complete_screen.dart';
import '../features/bills/ui/customer_bill_screen.dart';
import '../features/cash/ui/cash_handover_screen.dart';
import '../features/cash/ui/cash_transfer_complete_screen.dart';
import '../features/cash/ui/cash_transfer_history_screen.dart';
import '../features/deliveries/data/business_book_repository.dart';
import '../features/deliveries/ui/delivery_book_screen.dart';
import '../features/deliveries/ui/delivery_entry_screen.dart';
import '../features/deliveries/ui/rate_list_screen.dart';
import '../features/home/ui/home_screen.dart';
import '../features/operations/ui/operations_screen.dart';
import '../features/operations/ui/operations_history_screen.dart';
import '../features/operations/ui/project_detail_screen.dart';
import '../features/operations/ui/services_projects_screen.dart';
import '../features/payments/ui/payment_complete_screen.dart';
import '../features/payments/ui/payment_entry_screen.dart';
import '../features/reports/ui/reports_screen.dart';
import '../features/settings/ui/yard_settings_screen.dart';
import 'shell_screen.dart';

class AuthRefreshNotifier extends ChangeNotifier {
  AuthRefreshNotifier(Stream<AuthState> stream) {
    _subscription = stream.listen((state) {
      if (state.event == AuthChangeEvent.passwordRecovery) {
        _isPasswordRecovery = true;
      } else if (state.event == AuthChangeEvent.signedIn ||
          state.event == AuthChangeEvent.signedOut ||
          state.event == AuthChangeEvent.userUpdated) {
        _isPasswordRecovery = false;
      }
      notifyListeners();
    });
  }

  bool _isPasswordRecovery = false;
  bool get isPasswordRecovery => _isPasswordRecovery;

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

      if (refreshNotifier.isPasswordRecovery) {
        return state.matchedLocation == '/reset-password'
            ? null
            : '/reset-password';
      }
      if (state.matchedLocation == '/reset-password') {
        return signedIn ? '/home' : '/login';
      }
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
      GoRoute(
        path: '/reset-password',
        name: 'reset-password',
        builder: (context, state) => const PasswordResetScreen(),
      ),
      GoRoute(
        path: '/app-lock',
        name: 'app-lock',
        builder: (context, state) => const AppLockScreen(),
      ),
      GoRoute(
        path: '/app-lock/setup',
        name: 'app-lock-setup',
        builder: (context, state) => const AppLockScreen(setup: true),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(currentLocation: state.matchedLocation, child: child),
        routes: [
          GoRoute(
            path: '/home',
            name: 'home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/customers',
            name: 'customers',
            builder: (context, state) => const CustomerListScreen(),
          ),
          GoRoute(
            path: '/dumper',
            name: 'dumper',
            builder: (context, state) =>
                const BusinessBookScreen(kind: BusinessBookKind.dumper),
          ),
          GoRoute(
            path: '/general',
            name: 'general',
            builder: (context, state) =>
                const BusinessBookScreen(kind: BusinessBookKind.general),
          ),
          GoRoute(
            path: '/more',
            name: 'more',
            builder: (context, state) => const MoreScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/customers/new',
        name: 'customer-new',
        builder: (context, state) => const CustomerFormScreen(),
      ),
      GoRoute(
        path: '/customers/archive',
        name: 'customer-archive',
        builder: (context, state) => const CustomerArchiveScreen(),
      ),
      GoRoute(
        path: '/customers/:id/edit',
        name: 'customer-edit',
        builder: (context, state) =>
            CustomerFormScreen(customerId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/customers/:id',
        name: 'customer-account',
        builder: (context, state) =>
            CustomerAccountScreen(customerId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/customers/:id/history',
        name: 'customer-khata-history',
        builder: (context, state) =>
            CustomerKhataHistoryScreen(customerId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/deliveries/new',
        name: 'delivery-new',
        builder: (context, state) => const DeliveryEntryScreen(),
      ),
      GoRoute(
        path: '/deliveries/rates',
        name: 'delivery-rates',
        builder: (context, state) => const RateListScreen(),
      ),
      GoRoute(
        path: '/payments/new',
        name: 'payment-new',
        builder: (context, state) => PaymentEntryScreen(
          customerId: state.uri.queryParameters['customerId'],
        ),
      ),
      GoRoute(
        path: '/payments/complete/:id',
        name: 'payment-complete',
        builder: (context, state) =>
            PaymentCompleteScreen(paymentId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/bills/complete/:id',
        name: 'bill-complete',
        builder: (context, state) => BillCompleteScreen(
          customerId: state.pathParameters['id']!,
          customerName: state.uri.queryParameters['name'] ?? 'Customer',
          billNumber: state.uri.queryParameters['bill'],
          remainingBalance: state.uri.queryParameters['remaining'],
          period: state.uri.queryParameters['period'],
        ),
      ),
      GoRoute(
        path: '/bills/:id',
        name: 'customer-bill',
        builder: (context, state) =>
            CustomerBillScreen(customerId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/cash',
        name: 'cash',
        builder: (context, state) => const CashHandoverScreen(),
      ),
      GoRoute(
        path: '/cash/history',
        name: 'cash-history',
        builder: (context, state) => const CashTransferHistoryScreen(),
      ),
      GoRoute(
        path: '/cash/complete/:id',
        name: 'cash-transfer-complete',
        builder: (context, state) =>
            CashTransferCompleteScreen(transferId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/operations',
        name: 'operations',
        builder: (context, state) => OperationsScreen(
          initialTabIndex:
              int.tryParse(state.uri.queryParameters['tab'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/operations/history',
        name: 'operations-history',
        builder: (context, state) => const OperationsHistoryScreen(),
      ),
      GoRoute(
        path: '/services',
        name: 'services',
        builder: (context, state) => ServicesProjectsScreen(
          initialTabIndex:
              int.tryParse(state.uri.queryParameters['tab'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/projects/:id',
        name: 'project-detail',
        builder: (context, state) =>
            ProjectDetailScreen(projectId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/reports',
        name: 'reports',
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: '/yard-settings',
        name: 'yard-settings',
        builder: (context, state) => const YardSettingsScreen(),
      ),
      GoRoute(
        path: '/backup',
        name: 'backup',
        builder: (context, state) => const CsvBackupScreen(),
      ),
    ],
  );
});
