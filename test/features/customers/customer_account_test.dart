import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sadaqat_app/features/customers/data/customer_account.dart';

void main() {
  test(
    'parses database totals and delivery values without recalculating them',
    () {
      final delivery = CustomerAccountDelivery.fromMap({
        'id': 'delivery-1',
        'delivery_date': '2026-12-06',
        'item_id': 'item-1',
        'loads': 2,
        'quantity': '4000.00',
        'unit': 'brick',
        'rate': '20.00',
        'total': '160000.00',
        'vehicle_id': null,
        'mark': 'NSR',
        'variant': '1 No',
        'notes': null,
        'items': {'name': 'Brick'},
        'vehicles': null,
      });
      final account = CustomerAccount.fromMap(
        {
          'customer_id': 'customer-1',
          'name': 'Ali Traders',
          'total_billed': '160000.00',
          'total_paid': '100000.00',
          'balance': '60000.00',
        },
        [delivery],
      );

      expect(account.totalBilled, Decimal.parse('160000.00'));
      expect(account.totalPaid, Decimal.parse('100000.00'));
      expect(account.balance, Decimal.parse('60000.00'));
      expect(account.deliveries.single.total, Decimal.parse('160000.00'));
      expect(account.deliveries.single.vehicleName, isNull);
    },
  );

  test('rejects a delivery row missing its item relationship', () {
    expect(
      () => CustomerAccountDelivery.fromMap({
        'id': 'delivery-1',
        'delivery_date': '2026-12-06',
        'item_id': 'item-1',
        'loads': 1,
        'quantity': '1',
        'unit': 'load',
        'rate': '10',
        'total': '10',
        'vehicle_id': null,
        'items': null,
        'vehicles': null,
      }),
      throwsFormatException,
    );
  });
}
