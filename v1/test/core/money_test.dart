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
    test('omits zero decimals and preserves non-zero decimals', () {
      expect(
        formatMoney(Decimal.parse('123456789012.3')),
        'Rs. 123,456,789,012.30',
      );
      expect(formatMoney(Decimal.parse('1234.00')), 'Rs. 1,234');
      expect(formatMoney(Decimal.parse('1234.50')), 'Rs. 1,234.50');
    });

    test('can retain zero decimals for brick rate list display', () {
      expect(
        formatMoney(Decimal.parse('1234'), showZeroDecimals: true),
        'Rs. 1,234.00',
      );
    });

    test('rounds half away from zero', () {
      expect(formatMoney(Decimal.parse('1.005')), 'Rs. 1.01');
      expect(formatMoney(Decimal.parse('-1.005')), 'Rs. -1.01');
    });

    test('does not show a negative zero after rounding', () {
      expect(formatMoney(Decimal.parse('-0.004')), 'Rs. 0');
    });
  });

  group('calculateDeliveryPreview', () {
    test('handles multiple loads and fractional rates', () {
      expect(
        calculateDeliveryPreview(
          loads: 2,
          quantity: Decimal.fromInt(4000),
          rate: Decimal.fromInt(20),
        ),
        Decimal.fromInt(160000),
      );
      expect(
        calculateDeliveryPreview(
          loads: 12,
          quantity: Decimal.one,
          rate: Decimal.parse('300.5'),
        ),
        Decimal.fromInt(3606),
      );
    });

    test('matches the pricing document delivery examples', () {
      expect(
        calculateDeliveryPreview(
          loads: 2,
          quantity: Decimal.one,
          rate: Decimal.fromInt(5500),
        ),
        Decimal.fromInt(11000),
      );
      expect(
        calculateDeliveryPreview(
          loads: 1,
          quantity: Decimal.fromInt(12),
          rate: Decimal.fromInt(300),
        ),
        Decimal.fromInt(3600),
      );
      expect(
        calculateDeliveryPreview(
          loads: 1,
          quantity: Decimal.one,
          rate: Decimal.fromInt(2500),
        ),
        Decimal.fromInt(2500),
      );
    });

    test('rounds to the database total precision', () {
      expect(
        calculateDeliveryPreview(
          loads: 1,
          quantity: Decimal.parse('1.25'),
          rate: Decimal.parse('0.01'),
        ),
        Decimal.parse('0.01'),
      );
    });

    test('rejects invalid loads, quantity and rate', () {
      expect(
        () => calculateDeliveryPreview(
          loads: 0,
          quantity: Decimal.one,
          rate: Decimal.one,
        ),
        throwsArgumentError,
      );
      expect(
        () => calculateDeliveryPreview(
          loads: 1,
          quantity: Decimal.zero,
          rate: Decimal.one,
        ),
        throwsArgumentError,
      );
      expect(
        () => calculateDeliveryPreview(
          loads: 1,
          quantity: Decimal.one,
          rate: Decimal.parse('-1'),
        ),
        throwsArgumentError,
      );
    });
  });
}
