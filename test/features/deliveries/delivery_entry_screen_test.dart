import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sadaqat_app/features/customers/data/customer_account.dart';
import 'package:sadaqat_app/features/customers/data/customer_balance.dart';
import 'package:sadaqat_app/features/customers/providers/customer_account_providers.dart';
import 'package:sadaqat_app/features/customers/providers/customer_providers.dart';
import 'package:sadaqat_app/features/deliveries/data/delivery_catalog.dart';
import 'package:sadaqat_app/features/deliveries/data/delivery_repository.dart';
import 'package:sadaqat_app/features/deliveries/providers/delivery_providers.dart';
import 'package:sadaqat_app/features/deliveries/ui/delivery_entry_screen.dart';
import 'package:sadaqat_app/features/offline_queue/providers/pending_entry_providers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../offline_queue/fake_pending_entry_storage.dart';

void main() {
  testWidgets('refreshes a cached customer account after saving a delivery', (
    WidgetTester tester,
  ) async {
    final repository = _FakeDeliveryRepository();
    var accountFetches = 0;
    final container = ProviderContainer(
      overrides: [
        deliveryRepositoryProvider.overrideWithValue(repository),
        deliveryCatalogProvider.overrideWith((ref) async => _catalog),
        cachedDeliveryCatalogProvider.overrideWith(
          () => _TestCachedCatalogNotifier(_catalog),
        ),
        activeCustomersProvider.overrideWith((ref) async => [_customer]),
        customerListSnapshotProvider.overrideWith(
          _TestCustomerListNotifier.new,
        ),
        customerAccountProvider(_customer.id).overrideWith((ref) async {
          accountFetches++;
          return CustomerAccount(
            customerId: _customer.id,
            name: _customer.name,
            totalBilled: Decimal.zero,
            totalPaid: Decimal.zero,
            balance: Decimal.zero,
            deliveries: const [],
          );
        }),
      ],
    );
    addTearDown(container.dispose);
    await container.read(customerAccountProvider(_customer.id).future);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: DeliveryEntryScreen(onAddCustomer: () async => null),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(accountFetches, 1);

    await tester.enterText(find.byKey(const Key('deliveryLoadsField')), '1');
    await tester.pump();
    await tester.tap(find.byKey(const Key('deliveryItemField')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kachra (service)').last);
    await tester.pumpAndSettle();
    await _chooseDropdownValue(
      tester,
      const Key('deliveryMeasureField'),
      'double tractor',
    );
    await _scrollTo(
      tester,
      find.byKey(const Key('selectDeliveryCustomerButton')),
    );
    await tester.tap(find.byKey(const Key('selectDeliveryCustomerButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ali Traders').last);
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.byKey(const Key('saveDeliveryButton')));
    await tester.tap(find.byKey(const Key('saveDeliveryButton')));
    await tester.pumpAndSettle();

    expect(find.text('Total from database: Rs. 2,500'), findsOneWidget);
    await container.read(customerAccountProvider(_customer.id).future);
    expect(accountFetches, 2);
  });

  test('delivery catalog cache round-trips rates and options', () {
    final snapshot = CachedDeliveryCatalog(
      catalog: _catalog,
      updatedAt: DateTime.utc(2026, 12, 9, 10),
      isCached: false,
    );

    final decoded = CachedDeliveryCatalog.fromJson(snapshot.toJson());

    expect(decoded.isCached, isTrue);
    expect(decoded.catalog.items.map((item) => item.name), [
      'Ret',
      'Brick',
      'Kachra',
    ]);
    expect(decoded.catalog.prices[0].rate, Decimal.fromInt(300));
    expect(decoded.catalog.prices[2].unit, 'double tractor');
    expect(decoded.updatedAt.toUtc(), snapshot.updatedAt.toUtc());
  });

  testWidgets('saves two loads of 4000 bricks and shows database total', (
    WidgetTester tester,
  ) async {
    final repository = _FakeDeliveryRepository();
    await _openDeliveryEntry(tester, repository);

    expect(
      tester
          .widget<DropdownButtonFormField<String>>(
            find.byKey(const Key('deliveryItemField')),
          )
          .onChanged,
      isNull,
    );
    await tester.enterText(find.byKey(const Key('deliveryLoadsField')), '2');
    await tester.pump();
    await tester.enterText(find.byKey(const Key('deliveryLoadsField')), '0');
    await tester.pump();
    expect(
      tester
          .widget<DropdownButtonFormField<String>>(
            find.byKey(const Key('deliveryItemField')),
          )
          .onChanged,
      isNull,
    );
    await tester.enterText(find.byKey(const Key('deliveryLoadsField')), '2');
    await tester.pump();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('deliveryLoadsField')))
          .controller!
          .text,
      '2',
    );
    expect(
      tester
          .widget<DropdownButtonFormField<String>>(
            find.byKey(const Key('deliveryItemField')),
          )
          .onChanged,
      isNotNull,
    );
    await tester.tap(find.byKey(const Key('deliveryItemField')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Brick').last);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, '4000'));
    await _chooseDropdownValue(
      tester,
      const Key('deliveryBrickMarkField'),
      'NSR',
    );
    await _chooseDropdownValue(
      tester,
      const Key('deliveryVariantField'),
      '1 No',
    );

    expect(
      tester
          .widget<DropdownButtonFormField<String>>(
            find.byKey(const Key('deliveryBrickMarkField')),
          )
          .initialValue,
      'NSR',
    );
    expect(
      tester
          .widget<DropdownButtonFormField<String>>(
            find.byKey(const Key('deliveryVariantField')),
          )
          .initialValue,
      '1 No',
    );
    expect(find.byKey(const Key('deliveryQuantityField')), findsNothing);
    await _scrollTo(tester, find.byKey(const Key('deliveryRateField')));
    expect(find.byKey(const Key('deliveryRateField')), findsOneWidget);
    await _scrollTo(tester, find.byKey(const Key('deliveryTotalPreview')));
    expect(find.text('Rs. 160,000'), findsOneWidget);

    await _scrollTo(
      tester,
      find.byKey(const Key('selectDeliveryCustomerButton')),
    );
    await tester.tap(find.byKey(const Key('selectDeliveryCustomerButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ali Traders').last);
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.byKey(const Key('saveDeliveryButton')));
    await tester.tap(find.byKey(const Key('saveDeliveryButton')));
    await tester.pumpAndSettle();

    expect(find.text('Total from database: Rs. 160,000'), findsOneWidget);
    expect(repository.savedLoads, 2);
    expect(repository.savedQuantity, Decimal.fromInt(4000));
    expect(repository.savedUnit, 'brick');
    expect(repository.savedMark, 'NSR');
    expect(repository.savedVariant, '1 No');
  });

  testWidgets('uses the rate list for 12 redi of zarang', (
    WidgetTester tester,
  ) async {
    final repository = _FakeDeliveryRepository();
    await _openDeliveryEntry(tester, repository);

    await tester.enterText(find.byKey(const Key('deliveryLoadsField')), '1');
    await tester.pump();
    await tester.tap(find.byKey(const Key('deliveryItemField')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ret').last);
    await tester.pumpAndSettle();
    await _chooseDropdownValue(
      tester,
      const Key('deliveryMeasureField'),
      'zarang',
    );
    await _scrollTo(tester, find.byKey(const Key('deliveryQuantityField')));
    await tester.enterText(find.byKey(const Key('deliveryQuantityField')), '0');
    await tester.pump();
    expect(find.byKey(const Key('deliveryRateField')), findsNothing);
    await tester.enterText(
      find.byKey(const Key('deliveryQuantityField')),
      '12',
    );
    await tester.pump();

    await _scrollTo(tester, find.byKey(const Key('deliveryRateField')));
    expect(find.byKey(const Key('deliveryRateField')), findsOneWidget);
    await _scrollTo(tester, find.byKey(const Key('deliveryTotalPreview')));
    expect(find.text('Rs. 3,600'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('deliveryRateField')))
          .controller!
          .text,
      '300',
    );
  });

  testWidgets('keeps entered details when saving fails offline', (
    WidgetTester tester,
  ) async {
    final storage = FakePendingEntryStorage();
    final repository = _FakeDeliveryRepository(
      onSave: (_) => throw const SocketException('offline'),
    );
    await _openDeliveryEntry(tester, repository, storage: storage);
    await tester.enterText(find.byKey(const Key('deliveryLoadsField')), '1');
    await tester.pump();
    await tester.tap(find.byKey(const Key('deliveryItemField')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kachra (service)').last);
    await tester.pumpAndSettle();
    await _chooseDropdownValue(
      tester,
      const Key('deliveryMeasureField'),
      'double tractor',
    );
    await _scrollTo(
      tester,
      find.byKey(const Key('selectDeliveryCustomerButton')),
    );
    await tester.tap(find.byKey(const Key('selectDeliveryCustomerButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ali Traders').last);
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.byKey(const Key('saveDeliveryButton')));
    await tester.tap(find.byKey(const Key('saveDeliveryButton')));
    await tester.pumpAndSettle();

    expect(find.text('Delivery saved on this phone'), findsOneWidget);
    expect(storage.entries, hasLength(1));
    expect(storage.entries.single.type.name, 'delivery');
    expect(storage.entries.single.payload['id'], repository.savedId);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(repository.saveAttempts, 1);
  });

  testWidgets('customer picker finds a name with a one-letter typo', (
    WidgetTester tester,
  ) async {
    final repository = _FakeDeliveryRepository();
    await _openDeliveryEntry(
      tester,
      repository,
      customers: [
        CustomerBalance(
          id: 'customer-2',
          name: 'Haji Abbas',
          balance: Decimal.zero,
        ),
      ],
    );
    await tester.enterText(find.byKey(const Key('deliveryLoadsField')), '1');
    await tester.pump();
    await tester.tap(find.byKey(const Key('deliveryItemField')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kachra (service)').last);
    await tester.pumpAndSettle();
    await _chooseDropdownValue(
      tester,
      const Key('deliveryMeasureField'),
      'double tractor',
    );
    await _scrollTo(
      tester,
      find.byKey(const Key('selectDeliveryCustomerButton')),
    );
    await tester.tap(find.byKey(const Key('selectDeliveryCustomerButton')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('deliveryCustomerSearchField')),
      'Haji Abas',
    );
    await tester.pump();

    expect(find.text('Haji Abbas'), findsOneWidget);
    expect(
      find.text(
        'A similar name exists. Check it before adding a new customer.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows an empty state when no active items are configured', (
    WidgetTester tester,
  ) async {
    final repository = _FakeDeliveryRepository();
    await _openDeliveryEntry(
      tester,
      repository,
      catalog: const DeliveryCatalog(
        items: [],
        prices: [],
        vehicles: [],
        brickMarks: [],
      ),
    );

    expect(
      find.text(
        'No active items are available. Ask the owner to check the rate list.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('changing bajri size clears the later measure selection', (
    WidgetTester tester,
  ) async {
    final catalog = DeliveryCatalog(
      items: const [
        DeliveryItem(
          id: 'bajri',
          name: 'Bajri',
          kind: 'product',
          isActive: true,
        ),
      ],
      prices: [
        ItemPrice(
          id: 'bajri-single',
          itemId: 'bajri',
          unit: 'single tractor',
          rate: Decimal.fromInt(5000),
          asksQuantity: false,
          sortOrder: 1,
          isActive: true,
        ),
      ],
      vehicles: const [],
      brickMarks: const [],
    );
    await _openDeliveryEntry(
      tester,
      _FakeDeliveryRepository(),
      catalog: catalog,
    );
    await tester.enterText(find.byKey(const Key('deliveryLoadsField')), '1');
    await tester.pump();
    await tester.tap(find.byKey(const Key('deliveryItemField')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bajri').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'zero'));
    await tester.pumpAndSettle();
    await _chooseDropdownValue(
      tester,
      const Key('deliveryMeasureField'),
      'single tractor',
    );
    await tester.tap(find.widgetWithText(ChoiceChip, 'adha'));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<DropdownButtonFormField<String>>(
            find.byKey(const Key('deliveryMeasureField')),
          )
          .initialValue,
      isNull,
    );
    expect(find.byKey(const Key('deliveryRateField')), findsNothing);
  });

  testWidgets('changing brick quantity clears mark and quality selections', (
    WidgetTester tester,
  ) async {
    await _openDeliveryEntry(tester, _FakeDeliveryRepository());
    await tester.enterText(find.byKey(const Key('deliveryLoadsField')), '1');
    await tester.pump();
    await tester.tap(find.byKey(const Key('deliveryItemField')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Brick').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '4000'));
    await _chooseDropdownValue(
      tester,
      const Key('deliveryBrickMarkField'),
      'NSR',
    );
    await _chooseDropdownValue(
      tester,
      const Key('deliveryVariantField'),
      '1 No',
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, 600));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '1000'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.byKey(const Key('deliveryBrickMarkField')));

    expect(
      tester
          .widget<DropdownButtonFormField<String>>(
            find.byKey(const Key('deliveryBrickMarkField')),
          )
          .initialValue,
      isNull,
    );
    expect(
      tester
          .widget<DropdownButtonFormField<String>>(
            find.byKey(const Key('deliveryVariantField')),
          )
          .initialValue,
      isNull,
    );
  });
}

Future<void> _openDeliveryEntry(
  WidgetTester tester,
  DeliveryRepository repository, {
  List<CustomerBalance>? customers,
  DeliveryCatalog? catalog,
  FakePendingEntryStorage? storage,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        deliveryRepositoryProvider.overrideWithValue(repository),
        deliveryCatalogProvider.overrideWith(
          (ref) async => catalog ?? _catalog,
        ),
        cachedDeliveryCatalogProvider.overrideWith(
          () => _TestCachedCatalogNotifier(catalog ?? _catalog),
        ),
        activeCustomersProvider.overrideWith(
          (ref) async => customers ?? [_customer],
        ),
        customerListSnapshotProvider.overrideWith(
          _TestCustomerListNotifier.new,
        ),
        pendingEntryStorageProvider.overrideWithValue(
          storage ?? FakePendingEntryStorage(),
        ),
        pendingEntryUserIdProvider.overrideWithValue('user-1'),
      ],
      child: MaterialApp(
        home: DeliveryEntryScreen(onAddCustomer: () async => null),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _chooseDropdownValue(
  WidgetTester tester,
  Key fieldKey,
  String label,
) async {
  await _scrollTo(tester, find.byKey(fieldKey));
  await tester.tap(find.byKey(fieldKey));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    250,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

final _customer = CustomerBalance(
  id: 'customer-1',
  name: 'Ali Traders',
  balance: Decimal.zero,
);

final _catalog = DeliveryCatalog(
  items: const [
    DeliveryItem(id: 'ret', name: 'Ret', kind: 'product', isActive: true),
    DeliveryItem(id: 'brick', name: 'Brick', kind: 'product', isActive: true),
    DeliveryItem(id: 'kachra', name: 'Kachra', kind: 'service', isActive: true),
  ],
  prices: [
    ItemPrice(
      id: 'ret-zarang',
      itemId: 'ret',
      unit: 'zarang',
      rate: Decimal.fromInt(300),
      asksQuantity: true,
      sortOrder: 1,
      isActive: true,
    ),
    ItemPrice(
      id: 'brick',
      itemId: 'brick',
      unit: 'brick',
      rate: Decimal.fromInt(20),
      asksQuantity: true,
      sortOrder: 1,
      isActive: true,
    ),
    ItemPrice(
      id: 'kachra-double',
      itemId: 'kachra',
      unit: 'double tractor',
      rate: Decimal.fromInt(2500),
      asksQuantity: false,
      sortOrder: 1,
      isActive: true,
    ),
  ],
  vehicles: const [],
  brickMarks: const [BrickMark(id: 'mark-nsr', name: 'NSR', isActive: true)],
);

class _TestCachedCatalogNotifier extends CachedDeliveryCatalogNotifier {
  _TestCachedCatalogNotifier(this.catalog);

  final DeliveryCatalog catalog;

  @override
  Future<CachedDeliveryCatalog> build() async => CachedDeliveryCatalog(
    catalog: catalog,
    updatedAt: DateTime(2026, 12, 9),
    isCached: false,
  );
}

class _TestCustomerListNotifier extends CustomerListNotifier {
  @override
  Future<CustomerListSnapshot> build() async => CustomerListSnapshot(
    customers: [_customer],
    updatedAt: DateTime(2026, 12, 9),
    isCached: false,
  );

  @override
  Future<bool> refresh() async => true;
}

class _FakeDeliveryRepository extends DeliveryRepository {
  _FakeDeliveryRepository({this.onSave}) : super(_createClient());

  static SupabaseClient _createClient() {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'public-test-key',
    );
    client.auth.stopAutoRefresh();
    return client;
  }

  final Future<void> Function(Decimal total)? onSave;
  int? savedLoads;
  int saveAttempts = 0;
  String? savedId;
  Decimal? savedQuantity;
  String? savedUnit;
  String? savedMark;
  String? savedVariant;

  @override
  Future<Decimal?> fetchLastRate({
    required String customerId,
    required String itemId,
    required String unit,
  }) async => null;

  @override
  Future<Decimal> saveDelivery({
    String? id,
    required int loads,
    required Decimal quantity,
    required String unit,
    required Decimal rate,
    required String customerId,
    required String itemId,
    required DateTime deliveryDate,
    String? vehicleId,
    String? mark,
    String? variant,
    String? notes,
  }) async {
    saveAttempts++;
    savedId = id;
    savedLoads = loads;
    savedQuantity = quantity;
    savedUnit = unit;
    savedMark = mark;
    savedVariant = variant;
    final total = Decimal.fromInt(loads) * quantity * rate;
    await onSave?.call(total);
    return total;
  }
}
