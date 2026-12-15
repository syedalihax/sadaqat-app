import 'dart:async';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sadaqat_app/features/customers/data/customer_balance.dart';
import 'package:sadaqat_app/features/customers/providers/customer_providers.dart';
import 'package:sadaqat_app/features/customers/ui/customer_list_screen.dart';
import 'package:sadaqat_app/features/deliveries/data/delivery_catalog.dart';
import 'package:sadaqat_app/features/deliveries/providers/delivery_providers.dart';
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
          _snapshotOverride(() async => [firstCustomer, secondCustomer]),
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
          _snapshotOverride(() async => []),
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
          _snapshotOverride(() async => []),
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
          _snapshotOverride(() async => await completer.future),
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
          _snapshotOverride(() async => []),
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

  testWidgets('cached customers hide balances and allow offline payments', (
    WidgetTester tester,
  ) async {
    CustomerBalance? selectedCustomer;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          _snapshotOverride(() async => [firstCustomer], isCached: true),
          pendingQueueOverride,
          pendingEntryCountOverride,
        ],
        child: MaterialApp(
          home: CustomerListScreen(
            onSignOut: () async {},
            onAddCustomer: () async => null,
            onEditCustomer: (_) async => null,
            onAddPayment: (customer) async {
              selectedCustomer = customer;
              return null;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ali Traders'), findsOneWidget);
    expect(find.textContaining('Offline copy'), findsOneWidget);
    expect(find.textContaining('Balance:'), findsNothing);
    expect(find.byTooltip('Edit customer'), findsNothing);

    await tester.tap(find.byKey(const Key('offlinePayment-customer-1')));
    await tester.pumpAndSettle();
    expect(selectedCustomer, firstCustomer);
  });

  testWidgets('refreshes account data after a saved payment', (
    WidgetTester tester,
  ) async {
    var customerLoads = 0;
    var paymentSaved = true;
    CustomerBalance? selectedCustomer;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          _snapshotOverride(() async {
            customerLoads++;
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
            onAddPayment: (customer) async {
              selectedCustomer = customer;
              return paymentSaved;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('offlinePayment-customer-1')));
    await tester.pumpAndSettle();

    expect(selectedCustomer, firstCustomer);
    expect(customerLoads, 2);

    paymentSaved = false;
    await tester.tap(find.byKey(const Key('offlinePayment-customer-1')));
    await tester.pumpAndSettle();

    expect(customerLoads, 2);
  });

  testWidgets('warns when customer data cannot refresh after payment', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          _snapshotOverride(
            () async => [firstCustomer],
            refreshSucceeds: false,
          ),
          pendingQueueOverride,
          pendingEntryCountOverride,
        ],
        child: MaterialApp(
          home: CustomerListScreen(
            onSignOut: () async {},
            onAddCustomer: () async => null,
            onEditCustomer: (_) async => null,
            onAddPayment: (_) async => true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('offlinePayment-customer-1')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Payment saved, but customer data could not refresh. Tap Refresh data.',
      ),
      findsOneWidget,
    );
  });

  test('customer snapshot round-trips exact balance data', () {
    final snapshot = CustomerListSnapshot(
      customers: [firstCustomer],
      updatedAt: DateTime.utc(2026, 12, 9, 10),
      isCached: false,
    );

    final decoded = CustomerListSnapshot.fromJson(snapshot.toJson());

    expect(decoded.isCached, isTrue);
    expect(decoded.customers.single.id, firstCustomer.id);
    expect(decoded.customers.single.balance, Decimal.zero);
    expect(snapshot.toJson(), isNot(contains('1200')));
    expect(decoded.updatedAt.toUtc(), snapshot.updatedAt.toUtc());
  });

  testWidgets('refresh button fetches customer and delivery data', (
    WidgetTester tester,
  ) async {
    var customerLoads = 0;
    _TestCatalogNotifier.refreshCalls = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          _snapshotOverride(() async {
            customerLoads++;
            return [firstCustomer];
          }),
          cachedDeliveryCatalogProvider.overrideWith(_TestCatalogNotifier.new),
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

    await tester.tap(find.byKey(const Key('refreshReferenceDataButton')));
    await tester.pumpAndSettle();

    expect(customerLoads, 2);
    expect(_TestCatalogNotifier.refreshCalls, 1);
    expect(find.text('Customer and delivery data refreshed.'), findsOneWidget);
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
          _snapshotOverride(() async => []),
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
          _snapshotOverride(() async => [firstCustomer, secondCustomer]),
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
          _snapshotOverride(() async {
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
          _snapshotOverride(() async {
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
      find.text(
        'Could not load customers or saved data. Check your internet and '
        'refresh.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Refresh data'));
    await tester.pumpAndSettle();

    expect(find.text('Ali Traders'), findsOneWidget);
    expect(attempts, 2);
  });
}

dynamic _snapshotOverride(
  Future<List<CustomerBalance>> Function() load, {
  bool isCached = false,
  bool refreshSucceeds = true,
}) => customerListSnapshotProvider.overrideWith(
  () => _TestCustomerListNotifier(
    load,
    isCached: isCached,
    refreshSucceeds: refreshSucceeds,
  ),
);

class _TestCustomerListNotifier extends CustomerListNotifier {
  _TestCustomerListNotifier(
    this.load, {
    this.isCached = false,
    this.refreshSucceeds = true,
  });

  final Future<List<CustomerBalance>> Function() load;
  final bool isCached;
  final bool refreshSucceeds;

  @override
  Future<CustomerListSnapshot> build() async => CustomerListSnapshot(
    customers: await load(),
    updatedAt: DateTime(2026, 12, 9, 10),
    isCached: isCached,
  );

  @override
  Future<bool> refresh() async {
    if (!refreshSucceeds) return false;
    try {
      state = AsyncData(await build());
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}

class _TestCatalogNotifier extends CachedDeliveryCatalogNotifier {
  static int refreshCalls = 0;

  @override
  Future<CachedDeliveryCatalog> build() async => CachedDeliveryCatalog(
    catalog: const DeliveryCatalog(
      items: [],
      prices: [],
      vehicles: [],
      brickMarks: [],
    ),
    updatedAt: DateTime(2026, 12, 9),
    isCached: false,
  );

  @override
  Future<bool> refresh() async {
    refreshCalls++;
    return true;
  }
}
