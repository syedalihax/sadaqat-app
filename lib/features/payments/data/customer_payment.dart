import 'package:decimal/decimal.dart';

import '../../../core/money.dart';

class CustomerPayment {
  const CustomerPayment({
    required this.id,
    required this.paymentDate,
    required this.amount,
    required this.method,
    this.notes,
  });

  final String id;
  final DateTime paymentDate;
  final Decimal amount;
  final String method;
  final String? notes;

  factory CustomerPayment.fromMap(Map<String, dynamic> row) {
    final id = row['id'];
    final paymentDate = row['payment_date'];
    final amount = row['amount'];
    final method = row['method'];
    final notes = row['notes'];

    if (id is! String ||
        paymentDate is! String ||
        amount == null ||
        method is! String ||
        method.trim().isEmpty ||
        (notes != null && notes is! String)) {
      throw const FormatException('Invalid customer payment row.');
    }

    return CustomerPayment(
      id: id,
      paymentDate: DateTime.parse(paymentDate),
      amount: parseMoney(amount),
      method: method,
      notes: notes,
    );
  }
}
