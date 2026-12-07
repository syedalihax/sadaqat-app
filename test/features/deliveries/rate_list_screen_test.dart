import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sadaqat_app/features/deliveries/data/delivery_catalog.dart';
import 'package:sadaqat_app/features/deliveries/data/delivery_repository.dart';
import 'package:sadaqat_app/features/deliveries/providers/delivery_providers.dart';
import 'package:sadaqat_app/features/deliveries/ui/rate_list_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  testWidgets('owner can edit a rate with decimal precision', (
    WidgetTester tester,
  ) async {
    final repository = _FakeDeliveryRepository();
    await _openRateList(tester, repository, role: 'owner');

    await tester.tap(find.byTooltip('Edit single tractor rate'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('editRateField')), '5500.5');
    await tester.tap(find.byKey(const Key('saveRateButton')));
    await tester.pumpAndSettle();

    expect(repository.updatedPriceId, 'ret-single');
    expect(repository.updatedRate, Decimal.parse('5500.5'));
  });

  testWidgets('staff can view rates but cannot edit them', (
    WidgetTester tester,
  ) async {
    final repository = _FakeDeliveryRepository();
    await _openRateList(tester, repository, role: 'staff');

    expect(find.text('Rs. 5,500'), findsOneWidget);
    expect(find.text('Rs. 20.00'), findsOneWidget);
    expect(
      find.text('Only the owner can change rates and marks.'),
      findsOneWidget,
    );
    expect(find.byTooltip('Edit single tractor rate'), findsNothing);
    expect(find.byKey(const Key('addMeasureButton')), findsNothing);
  });
}

Future<void> _openRateList(
  WidgetTester tester,
  DeliveryRepository repository, {
  required String role,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        deliveryRepositoryProvider.overrideWithValue(repository),
        deliveryCatalogProvider.overrideWith((ref) async => _catalog),
        currentUserRoleProvider.overrideWith((ref) async => role),
      ],
      child: const MaterialApp(home: RateListScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

final _catalog = DeliveryCatalog(
  items: const [
    DeliveryItem(id: 'ret', name: 'Ret', kind: 'product', isActive: true),
    DeliveryItem(id: 'brick', name: 'Brick', kind: 'product', isActive: true),
  ],
  prices: [
    ItemPrice(
      id: 'ret-single',
      itemId: 'ret',
      unit: 'single tractor',
      rate: Decimal.fromInt(5500),
      asksQuantity: false,
      sortOrder: 1,
      isActive: true,
    ),
    ItemPrice(
      id: 'brick-rate',
      itemId: 'brick',
      unit: 'brick',
      rate: Decimal.fromInt(20),
      asksQuantity: false,
      sortOrder: 2,
      isActive: true,
    ),
  ],
  vehicles: const [],
  brickMarks: const [],
);

class _FakeDeliveryRepository extends DeliveryRepository {
  _FakeDeliveryRepository() : super(_createClient());

  static SupabaseClient _createClient() {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'public-test-key',
    );
    client.auth.stopAutoRefresh();
    return client;
  }

  String? updatedPriceId;
  Decimal? updatedRate;

  @override
  Future<void> updateRate(String priceId, Decimal rate) async {
    updatedPriceId = priceId;
    updatedRate = rate;
  }
}
