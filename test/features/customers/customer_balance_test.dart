import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sadaqat_app/features/customers/data/customer_balance.dart';

void main() {
  test('parses the database balance without losing decimal precision', () {
    final customer = CustomerBalance.fromMap({
      'customer_id': 'customer-1',
      'name': 'Ali Traders',
      'phone': '03001234567',
      'balance': '1234.50',
    });

    expect(customer.id, 'customer-1');
    expect(customer.name, 'Ali Traders');
    expect(customer.balance, Decimal.parse('1234.50'));
    expect(customer.phone, '03001234567');
  });

  test('rejects rows missing required fields', () {
    expect(
      () => CustomerBalance.fromMap({
        'customer_id': 'customer-1',
        'balance': '12.00',
      }),
      throwsFormatException,
    );
  });
}
