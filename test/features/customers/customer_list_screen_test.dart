import 'dart:async';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sadaqat_app/features/customers/data/customer_balance.dart';
import 'package:sadaqat_app/features/customers/providers/customer_providers.dart';
import 'package:sadaqat_app/features/customers/ui/customer_list_screen.dart';
import 'package:sadaqat_app/features/offline_queue/data/pending_entry.dart';
import 'package:sadaqat_app/features/offline_queue/data/pending_entry_sync_service.dart';
import 'package:sadaqat_app/features/offline_queue/providers/pending_entry_providers.dart';

import '../offline_queue/fake_pending_entry_storage.dart';

void main() {
  final pendingQueueOverride = pendingEntrySyncServiceProvider
      .overrideWithValue(
        PendingEntrySyncService(
          storage: FakePendingEntryStorage(),
          currentUserId: () => null,
          syncDelivery: (_) async {},
          syncPayment: (_) async {},
        ),
      );
  final pendingEntryCountOverride = pendingEntryCountProvider.overrideWith(
    (ref) async => 0,
  );
  final firstCustomer = CustomerBalance(
    id: 'customer-1',
    name: 'Ali Traders',
    balance: Decimal.fromInt(1200),
  );
  final secondCustomer = CustomerBalance(
    id: 'customer-2',
    name: 'Bismillah Building',
    balance: Decimal.fromInt(0),
  );

  testWidgets('shows balances and filters names without case sensitivity', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeCustomersProvider.overrideWith(
            (ref) async => [firstCustomer, secondCustomer],
          ),
          pendingQueueOverride,
          pendingEntryCountOverride,
        ],
        child: MaterialApp(
          home: CustomerListScreen(
            onSignOut: () async {},
            onAddCustomer: () async => null,
            onEditCustomer: (_) async => null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ali Traders'), findsOneWidget);
    expect(find.text('Balance: Rs. 1,200'), findsOneWidget);
    expect(find.text('Bismillah Building'), findsOneWidget);
    expect(find.text('Balance: Rs. 0'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('customerSearchField')), 'BIS');
    await tester.pump();

    expect(find.text('Bismillah Building'), findsOneWidget);
    expect(find.text('Ali Traders'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('customerSearchField')),
      'not found',
    );
    await tester.pump();
    expect(find.text('No matching customers.'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(find.text('Ali Traders'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('customerSearchField')))
          .controller!
          .text,
      isEmpty,
    );
  });

  testWidgets('opens reports from the customer list', (
    WidgetTester tester,
  ) async {
    var reportsOpened = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeCustomersProvider.overrideWith((ref) async => []),
          pendingQueueOverride,
          pendingEntryCountOverride,
        ],
        child: MaterialApp(
          home: CustomerListScreen(
            onSignOut: () async {},
            onAddCustomer: () async => null,
            onEditCustomer: (_) async => null,
            onOpenReports: () async {
              reportsOpened = true;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('openReportsButton')));
    await tester.pump();

    expect(reportsOpened, isTrue);
  });

  testWidgets('opens the CSV backup screen from the customer list', (
    WidgetTester tester,
  ) async {
    var backupOpened = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeCustomersProvider.overrideWith((ref) async => []),
          pendingQueueOverride,
          pendingEntryCountOverride,
        ],
        child: MaterialApp(
          home: CustomerListScreen(
            onSignOut: () async {},
            onAddCustomer: () async => null,
            onEditCustomer: (_) async => null,
            onOpenBackup: () async {
              backupOpened = true;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('openCsvBackupButton')));
    await tester.pump();

    expect(backupOpened, isTrue);
  });

  testWidgets('shows a loading state while customers are being fetched', (
    WidgetTester tester,
  ) async {
    final completer = Completer<List<CustomerBalance>>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeCustomersProvider.overrideWith((ref) => completer.future),
          pendingQueueOverride,
          pendingEntryCountOverride,
        ],
        child: MaterialApp(
          home: CustomerListScreen(
            onSignOut: () async {},
            onAddCustomer: () async => null,
            onEditCustomer: (_) async => null,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    completer.complete([firstCustomer]);
    await tester.pumpAndSettle();

    expect(find.text('Ali Traders'), findsOneWidget);
  });

  testWidgets('shows an empty state when there are no customers', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeCustomersProvider.overrideWith((ref) async => []),
          pendingQueueOverride,
          pendingEntryCountOverride,
        ],
        child: MaterialApp(
          home: CustomerListScreen(
            onSignOut: () async {},
            onAddCustomer: () async => null,
            onEditCustomer: (_) async => null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No customers yet.'), findsOneWidget);
  });

  testWidgets('shows queued entries and lets the user retry syncing', (
    WidgetTester tester,
  ) async {
    final storage = FakePendingEntryStorage()
      ..entries.add(
        PendingEntry(
          id: 'delivery-1',
          type: PendingEntryType.delivery,
          createdBy: 'user-1',
          queuedAt: DateTime.utc(2026, 12, 12),
          payload: {'id': 'delivery-1'},
        ),
      );
    var attempts = 0;
    final syncService = PendingEntrySyncService(
      storage: storage,
      currentUserId: () => 'user-1',
      syncDelivery: (_) async {
        attempts++;
        if (attempts == 1) throw TimeoutException('offline');
      },
      syncPayment: (_) async {},
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeCustomersProvider.overrideWith((ref) async => []),
          pendingEntrySyncServiceProvider.overrideWithValue(syncService),
          pendingEntryCountProvider.overrideWith(
            (ref) async => storage.entries.length,
          ),
        ],
        child: MaterialApp(
          home: CustomerListScreen(
            onSignOut: () async {},
            onAddCustomer: () async => null,
            onEditCustomer: (_) async => null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 saved entry waiting to sync.'), findsOneWidget);
    expect(
      find.text('No internet connection. Your entries are still saved here.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('syncPendingEntriesButton')));
    await tester.pumpAndSettle();

    expect(storage.entries, isEmpty);
    expect(find.byKey(const Key('pendingEntryBanner')), findsNothing);
    expect(find.text('1 saved entry synced.'), findsOneWidget);
  });

  testWidgets('refreshes search results when the keyboard is dismissed', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeCustomersProvider.overrideWith(
            (ref) async => [firstCustomer, secondCustomer],
          ),
          pendingQueueOverride,
          pendingEntryCountOverride,
        ],
        child: MaterialApp(
          home: CustomerListScreen(
            onSignOut: () async {},
            onAddCustomer: () async => null,
            onEditCustomer: (_) async => null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final searchField = find.byKey(const Key('customerSearchField'));
    await tester.enterText(searchField, 'not found');
    await tester.pump();
    expect(find.text('No matching customers.'), findsOneWidget);

    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    tester.widget<TextField>(searchField).controller!.clear();
    await tester.pump();
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();

    expect(find.text('Ali Traders'), findsOneWidget);
    expect(find.text('Bismillah Building'), findsOneWidget);
  });

  testWidgets('opens add/edit actions and refreshes after saving', (
    WidgetTester tester,
  ) async {
    var loads = 0;
    var addCalls = 0;
    CustomerBalance? editedCustomer;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeCustomersProvider.overrideWith((ref) async {
            loads++;
            return [firstCustomer];
          }),
          pendingQueueOverride,
          pendingEntryCountOverride,
        ],
        child: MaterialApp(
          home: CustomerListScreen(
            onSignOut: () async {},
            onAddCustomer: () async {
              addCalls++;
              return true;
            },
            onEditCustomer: (customer) async {
              editedCustomer = customer;
              return true;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add customer'));
    await tester.pumpAndSettle();
    expect(addCalls, 1);
    expect(loads, 2);

    await tester.tap(find.byTooltip('Edit customer'));
    await tester.pumpAndSettle();
    expect(editedCustomer, firstCustomer);
    expect(loads, 3);
  });

  testWidgets('shows an error and retries loading customers', (
    WidgetTester tester,
  ) async {
    var attempts = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeCustomersProvider.overrideWith((ref) async {
            attempts++;
            if (attempts == 1) throw const SocketException('offline');
            return [firstCustomer];
          }),
          pendingQueueOverride,
          pendingEntryCountOverride,
        ],
        child: MaterialApp(
          home: CustomerListScreen(
            onSignOut: () async {},
            onAddCustomer: () async => null,
            onEditCustomer: (_) async => null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Could not load customers. Check your internet and try again.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Ali Traders'), findsOneWidget);
    expect(attempts, 2);
  });
}
