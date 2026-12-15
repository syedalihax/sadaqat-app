import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sadaqat_app/app/router.dart';
import 'package:sadaqat_app/features/bills/ui/customer_bill_preview_screen.dart';
import 'package:sadaqat_app/features/customers/data/customer_account.dart';
import 'package:sadaqat_app/features/customers/data/customer_balance.dart';
import 'package:sadaqat_app/features/offline_queue/data/pending_entry_sync_service.dart';
import 'package:sadaqat_app/features/offline_queue/providers/pending_entry_providers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/offline_queue/fake_pending_entry_storage.dart';

void main() {
  test('redirects logged-out users away from protected routes', () {
    expect(authRedirect(isAuthenticated: false, location: '/'), '/login');
  });

  test('allows logged-out users to open the login screen', () {
    expect(authRedirect(isAuthenticated: false, location: '/login'), isNull);
  });

  test('sends authenticated users from login to the home screen', () {
    expect(authRedirect(isAuthenticated: true, location: '/login'), '/');
  });

  test('allows authenticated users to open protected routes', () {
    expect(authRedirect(isAuthenticated: true, location: '/'), isNull);
  });

  testWidgets('logged-out users cannot open the home route', (
    WidgetTester tester,
  ) async {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'public-test-key',
    );
    final appRouter = AppRouter(client);
    addTearDown(() {
      appRouter.dispose();
      client.auth.stopAutoRefresh();
    });

    await tester.pumpWidget(MaterialApp.router(routerConfig: appRouter.router));
    appRouter.router.go('/');
    await tester.pumpAndSettle();

    expect(find.text('Log in'), findsOneWidget);
  });

  testWidgets('new customer route opens the customer form', (
    WidgetTester tester,
  ) async {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'public-test-key',
    );
    final appRouter = AppRouter(client, isAuthenticated: () => true);
    addTearDown(() {
      appRouter.dispose();
      client.auth.stopAutoRefresh();
    });

    await tester.pumpWidget(
      _withPendingQueue(MaterialApp.router(routerConfig: appRouter.router)),
    );
    await tester.pump();
    appRouter.router.push<bool>('/customers/new');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Add customer'), findsOneWidget);
  });

  testWidgets('new payment route opens the payment form for its customer', (
    WidgetTester tester,
  ) async {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'public-test-key',
    );
    final appRouter = AppRouter(client, isAuthenticated: () => true);
    addTearDown(() {
      appRouter.dispose();
      client.auth.stopAutoRefresh();
    });

    await tester.pumpWidget(
      _withPendingQueue(MaterialApp.router(routerConfig: appRouter.router)),
    );
    appRouter.router.push<bool>(
      '/customers/customer-1/payments/new',
      extra: CustomerBalance(
        id: 'customer-1',
        name: 'Ali Traders',
        balance: Decimal.fromInt(5000),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Add payment · Ali Traders'), findsOneWidget);
    expect(find.byKey(const Key('paymentAmountField')), findsOneWidget);
  });

  testWidgets('customer bill route opens for the matching account', (
    WidgetTester tester,
  ) async {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'public-test-key',
    );
    final appRouter = AppRouter(client, isAuthenticated: () => true);
    addTearDown(() {
      appRouter.dispose();
      client.auth.stopAutoRefresh();
    });

    await tester.pumpWidget(
      _withPendingQueue(MaterialApp.router(routerConfig: appRouter.router)),
    );
    appRouter.router.push<void>(
      '/customers/customer-1/bill',
      extra: CustomerBillPreviewArguments(
        account: CustomerAccount(
          customerId: 'customer-1',
          name: 'Ali Traders',
          totalBilled: Decimal.fromInt(10),
          totalPaid: Decimal.zero,
          balance: Decimal.fromInt(10),
          deliveries: const [],
        ),
        dateRange: null,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bill PDF'), findsOneWidget);
    expect(
      find.text(
        'Bill shop details are not configured. Please contact the app administrator.',
      ),
      findsOneWidget,
    );
  });
}

Widget _withPendingQueue(Widget child) => ProviderScope(
  overrides: [
    pendingEntrySyncServiceProvider.overrideWithValue(
      PendingEntrySyncService(
        storage: FakePendingEntryStorage(),
        currentUserId: () => null,
        syncDelivery: (_) async {},
        syncPayment: (_) async {},
      ),
    ),
    pendingEntryCountProvider.overrideWith((ref) async => 0),
  ],
  child: child,
);
