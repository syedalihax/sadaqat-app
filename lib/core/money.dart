import 'package:decimal/decimal.dart';

Decimal parseMoney(Object value) => Decimal.parse(value.toString());

String formatMoney(Decimal amount) {
  final rounded = amount.round(scale: 2);
  final isNegative = rounded.sign < 0;
  final fixed = rounded.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final groupedWhole = _groupDigits(parts[0]);

  return 'Rs. ${isNegative ? '-' : ''}$groupedWhole.${parts[1]}';
}

String _groupDigits(String digits) {
  final result = StringBuffer();

  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) {
      result.write(',');
    }
    result.write(digits[index]);
  }

  return result.toString();
}
