import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/auth/ui/login_screen.dart';
import '../features/bills/ui/customer_bill_preview_screen.dart';
import '../features/backup/ui/csv_backup_screen.dart';
import '../features/customers/data/customer_balance.dart';
import '../features/customers/ui/customer_account_screen.dart';
import '../features/customers/ui/customer_form_screen.dart';
import '../features/customers/ui/customer_list_screen.dart';
import '../features/deliveries/ui/delivery_edit_screen.dart';
import '../features/deliveries/ui/delivery_entry_screen.dart';
import '../features/deliveries/ui/rate_list_screen.dart';
import '../features/payments/ui/payment_entry_screen.dart';
import '../features/reports/ui/delivery_report_screen.dart';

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
  AppRouter(SupabaseClient client, {bool Function()? isAuthenticated}) {
    router = GoRouter(
      initialLocation: '/login',
      redirect: (context, state) => authRedirect(
        isAuthenticated:
            isAuthenticated?.call() ?? client.auth.currentSession != null,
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
          builder: (context, state) => CustomerListScreen(
            onSignOut: client.auth.signOut,
            onAddDelivery: () => router.push<void>('/deliveries/new'),
            onOpenRateList: () => router.push<void>('/rates'),
            onOpenReports: () => router.push<void>('/reports'),
            onOpenBackup: () => router.push<void>('/backup'),
            onAddCustomer: () => router.push<bool>('/customers/new'),
            onEditCustomer: (customer) => router.push<bool>(
              '/customers/${customer.id}/edit',
              extra: customer,
            ),
            onOpenAccount: (customer) =>
                router.push<void>('/customers/${customer.id}', extra: customer),
            onAddPayment: (customer) => router.push<bool>(
              '/customers/${customer.id}/payments/new',
              extra: customer,
            ),
          ),
        ),
        GoRoute(
          path: '/customers/new',
          builder: (context, state) => const CustomerFormScreen(),
        ),
        GoRoute(
          path: '/customers/:customerId/payments/new',
          redirect: (context, state) {
            final customer = state.extra;
            if (customer is CustomerBalance &&
                customer.id == state.pathParameters['customerId']) {
              return null;
            }
            return '/';
          },
          builder: (context, state) {
            final customer = state.extra;
            if (customer is! CustomerBalance) {
              return const Scaffold(
                body: Center(child: Text('Customer not found.')),
              );
            }
            return PaymentEntryScreen(customer: customer);
          },
        ),
        GoRoute(
          path: '/customers/:customerId/bill',
          redirect: (context, state) {
            final arguments = state.extra;
            if (arguments is CustomerBillPreviewArguments &&
                arguments.account.customerId ==
                    state.pathParameters['customerId']) {
              return null;
            }
            return '/';
          },
          builder: (context, state) {
            final arguments = state.extra;
            if (arguments is! CustomerBillPreviewArguments) {
              return const Scaffold(
                body: Center(child: Text('Customer bill is not available.')),
              );
            }
            return CustomerBillPreviewScreen(arguments: arguments);
          },
        ),
        GoRoute(
          path: '/customers/:customerId',
          redirect: (context, state) {
            final customer = state.extra;
            if (customer is CustomerBalance &&
                customer.id == state.pathParameters['customerId']) {
              return null;
            }
            return '/';
          },
          builder: (context, state) {
            final customer = state.extra;
            if (customer is! CustomerBalance) {
              return const Scaffold(
                body: Center(child: Text('Customer not found.')),
              );
            }
            return CustomerAccountScreen(
              customer: customer,
              onAddPayment: (customer) => router.push<bool>(
                '/customers/${customer.id}/payments/new',
                extra: customer,
              ),
              onCreateBill: (account, dateRange) => router.push<void>(
                '/customers/${customer.id}/bill',
                extra: CustomerBillPreviewArguments(
                  account: account,
                  dateRange: dateRange,
                ),
              ),
              onEditDelivery: (customer, delivery) => router.push<bool>(
                '/customers/${customer.id}/deliveries/${delivery.id}/edit',
                extra: DeliveryEditArguments(
                  customer: customer,
                  delivery: delivery,
                ),
              ),
            );
          },
        ),
        GoRoute(
          path: '/deliveries/new',
          builder: (context, state) => DeliveryEntryScreen(
            onAddCustomer: () => router.push<bool>('/customers/new'),
          ),
        ),
        GoRoute(
          path: '/rates',
          builder: (context, state) => const RateListScreen(),
        ),
        GoRoute(
          path: '/reports',
          builder: (context, state) => const DeliveryReportScreen(),
        ),
        GoRoute(
          path: '/backup',
          builder: (context, state) => const CsvBackupScreen(),
        ),
        GoRoute(
          path: '/customers/:customerId/edit',
          redirect: (context, state) =>
              state.extra is CustomerBalance ? null : '/',
          builder: (context, state) {
            final customer = state.extra;
            if (customer is! CustomerBalance) {
              return const Scaffold(
                body: Center(child: Text('Customer not found.')),
              );
            }
            return CustomerFormScreen(customer: customer);
          },
        ),
        GoRoute(
          path: '/customers/:customerId/deliveries/:deliveryId/edit',
          redirect: (context, state) {
            final arguments = state.extra;
            if (arguments is DeliveryEditArguments &&
                arguments.customer.id == state.pathParameters['customerId'] &&
                arguments.delivery.id == state.pathParameters['deliveryId']) {
              return null;
            }
            return '/';
          },
          builder: (context, state) {
            final arguments = state.extra;
            if (arguments is! DeliveryEditArguments) {
              return const Scaffold(
                body: Center(child: Text('Delivery not found.')),
              );
            }
            return DeliveryEditScreen(
              customer: arguments.customer,
              delivery: arguments.delivery,
            );
          },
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
