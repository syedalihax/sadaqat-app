import 'package:decimal/decimal.dart';

const _urduMonths = [
  'جنوری',
  'فروری',
  'مارچ',
  'اپریل',
  'مئی',
  'جون',
  'جولائی',
  'اگست',
  'ستمبر',
  'اکتوبر',
  'نومبر',
  'دسمبر',
];

const _urduWeekdays = ['پیر', 'منگل', 'بدھ', 'جمعرات', 'جمعہ', 'ہفتہ', 'اتوار'];

String formatIndianNumber(Decimal value) {
  var text = value.toString();
  final negative = text.startsWith('-');
  if (negative) text = text.substring(1);

  final parts = text.split('.');
  final integer = BigInt.parse(parts.first).toString();
  final groupedInteger = integer.length <= 3
      ? integer
      : '${integer.substring(0, integer.length - 3).replaceAllMapped(RegExp(r'\B(?=(\d{2})+(?!\d))'), (match) => ',')},${integer.substring(integer.length - 3)}';
  final fraction = parts.length > 1
      ? parts[1].replaceFirst(RegExp(r'0+$'), '')
      : '';
  return '${negative ? '-' : ''}$groupedInteger'
      '${fraction.isEmpty ? '' : '.$fraction'}';
}

String formatMoney(Decimal amount) => 'روپے ${formatIndianNumber(amount)}';

String formatUrduDate(DateTime date) =>
    '${_urduWeekdays[date.weekday - 1]}، ${date.day} '
    '${_urduMonths[date.month - 1]} ${date.year}';

String formatShortUrduDate(DateTime date) =>
    '${date.day} ${_urduMonths[date.month - 1]}';

String formatDateInput(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/${date.year}';

String formatUrduTime(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final period = switch (time.hour) {
    < 12 => 'صبح',
    < 16 => 'دوپہر',
    < 19 => 'شام',
    _ => 'رات',
  };
  return '$hour:${time.minute.toString().padLeft(2, '0')} $period';
}
