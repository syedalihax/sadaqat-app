import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sadaqat_app/core/money.dart';

void main() {
  group('parseMoney', () {
    test('preserves decimal precision', () {
      expect(parseMoney('1234.50'), Decimal.parse('1234.50'));
      expect(parseMoney(Decimal.parse('0.10')), Decimal.parse('0.10'));
    });

    test('rejects invalid input', () {
      expect(() => parseMoney('Rs. 12.00'), throwsFormatException);
      expect(() => parseMoney(''), throwsFormatException);
    });
  });

  group('formatMoney', () {
    test('formats large values with Rs. and two decimal places', () {
      expect(
        formatMoney(Decimal.parse('123456789012.3')),
        'Rs. 123,456,789,012.30',
      );
    });

    test('rounds half away from zero', () {
      expect(formatMoney(Decimal.parse('1.005')), 'Rs. 1.01');
      expect(formatMoney(Decimal.parse('-1.005')), 'Rs. -1.01');
    });

    test('does not show a negative zero after rounding', () {
      expect(formatMoney(Decimal.parse('-0.004')), 'Rs. 0.00');
    });
  });
}
