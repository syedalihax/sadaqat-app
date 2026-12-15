import 'package:decimal/decimal.dart';

import '../../../core/money.dart';

class CustomerBalance {
  const CustomerBalance({
    required this.id,
    required this.name,
    required this.balance,
    this.phone,
  });

  final String id;
  final String name;
  final Decimal balance;
  final String? phone;

  factory CustomerBalance.fromMap(Map<String, dynamic> row) {
    final id = row['customer_id'];
    final name = row['name'];
    final balance = row['balance'];
    final phone = row['phone'];

    if (id is! String || name is! String || balance == null) {
      throw const FormatException('Invalid customer balance row.');
    }

    String? parsedPhone;
    if (phone is String) {
      parsedPhone = phone;
    } else if (phone != null) {
      throw const FormatException('Invalid customer phone.');
    }

    return CustomerBalance(
      id: id,
      name: name,
      balance: parseMoney(balance),
      phone: parsedPhone,
    );
  }
}
