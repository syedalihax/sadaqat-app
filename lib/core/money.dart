import 'package:decimal/decimal.dart';

Decimal parseMoney(Object value) => Decimal.parse(value.toString());

Decimal calculateDeliveryPreview({
  required int loads,
  required Decimal quantity,
  required Decimal rate,
}) {
  if (loads < 1) {
    throw ArgumentError.value(loads, 'loads', 'Loads must be at least one.');
  }
  if (quantity <= Decimal.zero) {
    throw ArgumentError.value(
      quantity,
      'quantity',
      'Quantity must be greater than zero.',
    );
  }
  if (rate < Decimal.zero) {
    throw ArgumentError.value(rate, 'rate', 'Rate cannot be negative.');
  }

  return (Decimal.fromInt(loads) * quantity * rate).round(scale: 2);
}

String formatMoney(Decimal amount, {bool showZeroDecimals = false}) {
  final rounded = amount.round(scale: 2);
  final isNegative = rounded.sign < 0;
  final fixed = rounded.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final groupedWhole = _groupDigits(parts[0]);
  final formattedAmount = !showZeroDecimals && parts[1] == '00'
      ? groupedWhole
      : '$groupedWhole.${parts[1]}';

  return 'Rs. ${isNegative ? '-' : ''}$formattedAmount';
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
