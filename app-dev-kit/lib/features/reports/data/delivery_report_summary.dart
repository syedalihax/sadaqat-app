import 'package:decimal/decimal.dart';

class BusinessReportSummary {
  const BusinessReportSummary({
    required this.deliveryCount,
    required this.totalLoads,
    required this.totalBilled,
    required this.paymentCount,
    required this.totalPaid,
    required this.serviceCount,
    required this.totalServiceAmount,
    required this.purchaseCount,
    required this.totalPurchases,
    required this.dieselCount,
    required this.totalDiesel,
    required this.expenseCount,
    required this.totalExpenses,
    required this.vehicles,
    required this.cashAccounts,
  });

  final int deliveryCount;
  final int totalLoads;
  final Decimal totalBilled;
  final int paymentCount;
  final Decimal totalPaid;
  final int serviceCount;
  final Decimal totalServiceAmount;
  final int purchaseCount;
  final Decimal totalPurchases;
  final int dieselCount;
  final Decimal totalDiesel;
  final int expenseCount;
  final Decimal totalExpenses;
  final List<BusinessReportVehicle> vehicles;
  final List<BusinessReportCashAccount> cashAccounts;

  factory BusinessReportSummary.fromJson(Map<String, dynamic> json) =>
      BusinessReportSummary(
        deliveryCount: _integer(json, 'delivery_count'),
        totalLoads: _integer(json, 'total_loads'),
        totalBilled: _decimal(json, 'total_billed'),
        paymentCount: _integer(json, 'payment_count'),
        totalPaid: _decimal(json, 'total_paid'),
        serviceCount: _integer(json, 'service_count'),
        totalServiceAmount: _decimal(json, 'total_service_amount'),
        purchaseCount: _integer(json, 'purchase_count'),
        totalPurchases: _decimal(json, 'total_purchases'),
        dieselCount: _integer(json, 'diesel_count'),
        totalDiesel: _decimal(json, 'total_diesel'),
        expenseCount: _integer(json, 'expense_count'),
        totalExpenses: _decimal(json, 'total_expenses'),
        vehicles: _objects(
          json,
          'vehicles',
        ).map(BusinessReportVehicle.fromJson).toList(growable: false),
        cashAccounts: _objects(
          json,
          'cash_accounts',
        ).map(BusinessReportCashAccount.fromJson).toList(growable: false),
      );
}

class BusinessReportVehicle {
  const BusinessReportVehicle({
    required this.id,
    required this.name,
    required this.driverName,
    required this.deliveryCount,
    required this.totalLoads,
    required this.totalBilled,
    required this.serviceCount,
    required this.totalServiceAmount,
    required this.expenseCount,
    required this.totalExpenses,
  });

  final String? id;
  final String name;
  final String? driverName;
  final int deliveryCount;
  final int totalLoads;
  final Decimal totalBilled;
  final int serviceCount;
  final Decimal totalServiceAmount;
  final int expenseCount;
  final Decimal totalExpenses;

  factory BusinessReportVehicle.fromJson(Map<String, dynamic> json) =>
      BusinessReportVehicle(
        id: json['vehicle_id']?.toString(),
        name: json['vehicle_name'].toString(),
        driverName: json['driver_name']?.toString(),
        deliveryCount: _integer(json, 'delivery_count'),
        totalLoads: _integer(json, 'total_loads'),
        totalBilled: _decimal(json, 'total_billed'),
        serviceCount: _integer(json, 'service_count'),
        totalServiceAmount: _decimal(json, 'total_service_amount'),
        expenseCount: _integer(json, 'expense_count'),
        totalExpenses: _decimal(json, 'total_expenses'),
      );
}

class BusinessReportCashAccount {
  const BusinessReportCashAccount({
    required this.id,
    required this.name,
    required this.kind,
    required this.balance,
  });

  final String id;
  final String name;
  final String kind;
  final Decimal balance;

  factory BusinessReportCashAccount.fromJson(Map<String, dynamic> json) =>
      BusinessReportCashAccount(
        id: json['id'].toString(),
        name: json['name'].toString(),
        kind: json['kind'].toString(),
        balance: _decimal(json, 'balance'),
      );
}

int _integer(Map<String, dynamic> json, String key) =>
    int.parse(json[key].toString());

Decimal _decimal(Map<String, dynamic> json, String key) =>
    Decimal.parse(json[key].toString());

List<Map<String, dynamic>> _objects(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! List) throw FormatException('Expected a list in "$key".');
  return [
    for (final item in value)
      if (item is Map)
        Map<String, dynamic>.from(item)
      else
        throw FormatException('Expected an object in "$key".'),
  ];
}
