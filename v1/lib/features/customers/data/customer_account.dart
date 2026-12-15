import 'package:decimal/decimal.dart';

import '../../../core/money.dart';
import '../../payments/data/customer_payment.dart';

class CustomerAccountDateRange {
  const CustomerAccountDateRange({
    required this.customerId,
    required this.startDate,
    required this.endDate,
  });

  final String customerId;
  final DateTime startDate;
  final DateTime endDate;

  @override
  bool operator ==(Object other) =>
      other is CustomerAccountDateRange &&
      other.customerId == customerId &&
      other.startDate == startDate &&
      other.endDate == endDate;

  @override
  int get hashCode => Object.hash(customerId, startDate, endDate);
}

class CustomerAccount {
  const CustomerAccount({
    required this.customerId,
    required this.name,
    required this.totalBilled,
    required this.totalPaid,
    required this.balance,
    required this.deliveries,
    this.payments = const [],
  });

  final String customerId;
  final String name;
  final Decimal totalBilled;
  final Decimal totalPaid;
  final Decimal balance;
  final List<CustomerAccountDelivery> deliveries;
  final List<CustomerPayment> payments;

  factory CustomerAccount.fromMap(
    Map<String, dynamic> row,
    List<CustomerAccountDelivery> deliveries, {
    List<CustomerPayment> payments = const [],
  }) {
    final customerId = row['customer_id'];
    final name = row['name'];
    final totalBilled = row['total_billed'];
    final totalPaid = row['total_paid'];
    final balance = row['balance'];

    if (customerId is! String ||
        name is! String ||
        totalBilled == null ||
        totalPaid == null ||
        balance == null) {
      throw const FormatException('Invalid customer account row.');
    }

    return CustomerAccount(
      customerId: customerId,
      name: name,
      totalBilled: parseMoney(totalBilled),
      totalPaid: parseMoney(totalPaid),
      balance: parseMoney(balance),
      deliveries: List.unmodifiable(deliveries),
      payments: List.unmodifiable(payments),
    );
  }
}

class CustomerAccountDelivery {
  const CustomerAccountDelivery({
    required this.id,
    required this.deliveryDate,
    required this.itemId,
    required this.itemName,
    required this.loads,
    required this.quantity,
    required this.unit,
    required this.rate,
    required this.total,
    this.outstandingAmount,
    this.vehicleId,
    this.vehicleName,
    this.mark,
    this.variant,
    this.notes,
  });

  final String id;
  final DateTime deliveryDate;
  final String itemId;
  final String itemName;
  final int loads;
  final Decimal quantity;
  final String unit;
  final Decimal rate;
  final Decimal total;
  final Decimal? outstandingAmount;
  final String? vehicleId;
  final String? vehicleName;
  final String? mark;
  final String? variant;
  final String? notes;

  factory CustomerAccountDelivery.fromMap(Map<String, dynamic> row) {
    final id = row['id'];
    final deliveryDate = row['delivery_date'];
    final itemId = row['item_id'];
    final loads = row['loads'];
    final quantity = row['quantity'];
    final unit = row['unit'];
    final rate = row['rate'];
    final total = row['total'];
    final rawOutstandingAmount = row['outstanding_amount'];
    final item = _relatedRow(row['items'], 'item')!;
    final itemName = item['name'];
    final vehicle = _relatedRow(row['vehicles'], 'vehicle', optional: true);
    final vehicleId = row['vehicle_id'];

    if (id is! String ||
        deliveryDate is! String ||
        itemId is! String ||
        loads is! num ||
        loads < 1 ||
        quantity == null ||
        unit is! String ||
        unit.trim().isEmpty ||
        rate == null ||
        total == null ||
        (rawOutstandingAmount != null && rawOutstandingAmount is! String) ||
        itemName is! String ||
        (vehicleId != null && vehicleId is! String)) {
      throw const FormatException('Invalid customer delivery row.');
    }

    final parsedVehicleId = _optionalString(vehicleId, 'vehicle id');
    final vehicleName = _optionalString(vehicle?['name'], 'vehicle name');
    final outstandingAmount = rawOutstandingAmount == null
        ? null
        : parseMoney(rawOutstandingAmount);
    if (outstandingAmount != null &&
        (outstandingAmount < Decimal.zero ||
            outstandingAmount > parseMoney(total))) {
      throw const FormatException('Invalid delivery outstanding amount.');
    }
    if (parsedVehicleId != null && vehicleName == null) {
      throw const FormatException('Invalid delivery vehicle.');
    }

    return CustomerAccountDelivery(
      id: id,
      deliveryDate: DateTime.parse(deliveryDate),
      itemId: itemId,
      itemName: itemName,
      loads: loads.toInt(),
      quantity: parseMoney(quantity),
      unit: unit,
      rate: parseMoney(rate),
      total: parseMoney(total),
      outstandingAmount: outstandingAmount,
      vehicleId: parsedVehicleId,
      vehicleName: vehicleName,
      mark: _optionalString(row['mark'], 'mark'),
      variant: _optionalString(row['variant'], 'variant'),
      notes: _optionalString(row['notes'], 'notes'),
    );
  }
}

Map<String, dynamic>? _relatedRow(
  Object? value,
  String field, {
  bool optional = false,
}) {
  if (value == null && optional) return null;
  if (value is Map) return Map<String, dynamic>.from(value);
  throw FormatException('Invalid delivery $field.');
}

String? _optionalString(Object? value, String field) {
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('Invalid delivery $field.');
}
