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
  testWidgets('authenticated user can edit a rate with decimal precision', (
    WidgetTester tester,
  ) async {
    final repository = _FakeDeliveryRepository();
    await _openRateList(tester, repository);

    await tester.tap(find.byTooltip('Edit single tractor rate'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('editRateField')), '5500.5');
    await tester.tap(find.byKey(const Key('saveRateButton')));
    await tester.pumpAndSettle();

    expect(repository.updatedPriceId, 'ret-single');
    expect(repository.updatedRate, Decimal.parse('5500.5'));
  });

  testWidgets('authenticated users can edit rates and marks', (
    WidgetTester tester,
  ) async {
    final repository = _FakeDeliveryRepository();
    await _openRateList(tester, repository);

    expect(find.text('Rs. 5,500'), findsOneWidget);
    expect(find.text('Rs. 20.00'), findsOneWidget);
    expect(find.byTooltip('Edit single tractor rate'), findsOneWidget);
    expect(find.byKey(const Key('addMeasureButton')), findsOneWidget);
    expect(find.byKey(const Key('addBrickMarkButton')), findsOneWidget);
    expect(find.byType(Switch), findsNWidgets(3));

    await tester.tap(find.byType(Switch).last);
    await tester.pumpAndSettle();
    expect(repository.updatedMarkId, 'mark-1');
    expect(repository.markIsActive, isFalse);
  });
}

Future<void> _openRateList(
  WidgetTester tester,
  DeliveryRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        deliveryRepositoryProvider.overrideWithValue(repository),
        deliveryCatalogProvider.overrideWith((ref) async => _catalog),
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
  brickMarks: const [BrickMark(id: 'mark-1', name: 'NSR', isActive: true)],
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
  String? updatedMarkId;
  bool? markIsActive;

  @override
  Future<void> updateRate(String priceId, Decimal rate) async {
    updatedPriceId = priceId;
    updatedRate = rate;
  }

  @override
  Future<void> setBrickMarkActive(String markId, bool isActive) async {
    updatedMarkId = markId;
    markIsActive = isActive;
  }
}
