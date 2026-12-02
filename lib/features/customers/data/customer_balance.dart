import 'package:decimal/decimal.dart';

import '../../../core/money.dart';

class CustomerBalance {
  const CustomerBalance({
    required this.id,
    required this.name,
    required this.balance,
  });

  final String id;
  final String name;
  final Decimal balance;

  factory CustomerBalance.fromMap(Map<String, dynamic> row) {
    final id = row['customer_id'];
    final name = row['name'];
    final balance = row['balance'];

    if (id is! String || name is! String || balance == null) {
      throw const FormatException('Invalid customer balance row.');
    }

    return CustomerBalance(id: id, name: name, balance: parseMoney(balance));
  }
}
