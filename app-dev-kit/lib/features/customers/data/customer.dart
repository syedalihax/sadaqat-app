import 'package:decimal/decimal.dart';

class CustomerSummary {
  const CustomerSummary({
    required this.id,
    required this.name,
    required this.phone,
    required this.isActive,
    required this.totalBilled,
    required this.totalPaid,
    required this.balance,
    this.address = '',
    this.notes = '',
  });

  final String id;
  final String name;
  final String phone;
  final bool isActive;
  final Decimal totalBilled;
  final Decimal totalPaid;
  final Decimal balance;
  final String address;
  final String notes;

  factory CustomerSummary.fromJson(Map<String, dynamic> json) {
    return CustomerSummary(
      id: json['customer_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      isActive: json['is_active'] as bool? ?? true,
      totalBilled: _decimal(json['total_billed']),
      totalPaid: _decimal(json['total_paid']),
      balance: _decimal(json['balance']),
      address: json['address']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
    );
  }

  static Decimal _decimal(dynamic value) =>
      Decimal.tryParse(value?.toString() ?? '') ?? Decimal.zero;
}

class CustomerAccountEntry {
  const CustomerAccountEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isPayment,
    required this.occurredAt,
  });

  final String id;
  final String title;
  final String subtitle;
  final Decimal amount;
  final bool isPayment;
  final DateTime occurredAt;
}
