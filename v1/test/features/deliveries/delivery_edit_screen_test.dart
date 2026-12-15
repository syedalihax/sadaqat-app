import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sadaqat_app/features/customers/data/customer_account.dart';
import 'package:sadaqat_app/features/customers/data/customer_balance.dart';
import 'package:sadaqat_app/features/deliveries/data/delivery_catalog.dart';
import 'package:sadaqat_app/features/deliveries/data/delivery_repository.dart';
import 'package:sadaqat_app/features/deliveries/providers/delivery_providers.dart';
import 'package:sadaqat_app/features/deliveries/ui/delivery_edit_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  testWidgets('saves edited delivery values and keeps invalid input disabled', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _FakeDeliveryRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deliveryRepositoryProvider.overrideWithValue(repository),
          deliveryCatalogProvider.overrideWith((ref) async => _catalog),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => DeliveryEditScreen(
                      customer: _customer,
                      delivery: _delivery,
                    ),
                  ),
                ),
                child: const Text('Open editor'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open editor'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('editDeliveryLoadsField')),
      '0',
    );
    await tester.pump();
    expect(
      tester
          .widget<ElevatedButton>(
            find.byKey(const Key('saveDeliveryChangesButton')),
          )
          .onPressed,
      isNull,
    );

    await tester.enterText(
      find.byKey(const Key('editDeliveryLoadsField')),
      '3',
    );
    await tester.enterText(
      find.byKey(const Key('editDeliveryQuantityField')),
      '2.5',
    );
    await tester.enterText(
      find.byKey(const Key('editDeliveryUnitField')),
      'zarang',
    );
    await tester.enterText(
      find.byKey(const Key('editDeliveryRateField')),
      '12.30',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('saveDeliveryChangesButton')));
    await tester.pumpAndSettle();

    expect(repository.updatedId, _delivery.id);
    expect(repository.updatedLoads, 3);
    expect(repository.updatedQuantity, Decimal.parse('2.5'));
    expect(repository.updatedUnit, 'zarang');
    expect(repository.updatedRate, Decimal.parse('12.30'));
    expect(find.text('Open editor'), findsOneWidget);
  });
}

final _customer = CustomerBalance(
  id: 'customer-1',
  name: 'Ali Traders',
  balance: Decimal.zero,
);

final _delivery = CustomerAccountDelivery(
  id: 'delivery-1',
  deliveryDate: DateTime(2026, 12, 6),
  itemId: 'item-1',
  itemName: 'Ret',
  loads: 1,
  quantity: Decimal.fromInt(1),
  unit: 'zarang',
  rate: Decimal.fromInt(300),
  total: Decimal.fromInt(300),
);

final _catalog = DeliveryCatalog(
  items: const [
    DeliveryItem(id: 'item-1', name: 'Ret', kind: 'product', isActive: true),
  ],
  prices: const [],
  vehicles: const [],
  brickMarks: const [],
);

class _FakeDeliveryRepository extends DeliveryRepository {
  _FakeDeliveryRepository() : super(_createClient());

  String? updatedId;
  int? updatedLoads;
  Decimal? updatedQuantity;
  String? updatedUnit;
  Decimal? updatedRate;

  @override
  Future<Decimal> updateDelivery({
    required String id,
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
    updatedId = id;
    updatedLoads = loads;
    updatedQuantity = quantity;
    updatedUnit = unit;
    updatedRate = rate;
    return Decimal.parse('36.90');
  }
}

SupabaseClient _createClient() {
  final client = SupabaseClient(
    'https://example.supabase.co',
    'public-test-key',
  );
  client.auth.stopAutoRefresh();
  return client;
}
