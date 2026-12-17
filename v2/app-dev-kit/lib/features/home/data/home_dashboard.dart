import 'package:decimal/decimal.dart';

class CashAccountSummary {
  const CashAccountSummary({
    required this.id,
    required this.name,
    required this.kind,
    required this.balance,
  });

  final String id;
  final String name;
  final String kind;
  final Decimal balance;
}

class HomeDashboardSummary {
  const HomeDashboardSummary({
    required this.todayDeliveriesCount,
    required this.todayDeliveriesTotal,
    required this.todayPaymentsCount,
    required this.todayPaymentsTotal,
    required this.customerOutstandingTotal,
    required this.cashAccounts,
    required this.todayDumperDeliveriesCount,
    required this.todayGeneralDeliveriesCount,
    required this.todayGeneralServicesCount,
    required this.activeCustomersCount,
    required this.vehicleCounts,
  });

  final int todayDeliveriesCount;
  final Decimal todayDeliveriesTotal;
  final int todayPaymentsCount;
  final Decimal todayPaymentsTotal;
  final Decimal customerOutstandingTotal;
  final List<CashAccountSummary> cashAccounts;
  final int todayDumperDeliveriesCount;
  final int todayGeneralDeliveriesCount;
  final int todayGeneralServicesCount;
  final int activeCustomersCount;
  final Map<String, int> vehicleCounts;

  Decimal get driverCashBalance {
    for (final account in cashAccounts) {
      if (account.kind == 'driver') return account.balance;
    }
    return Decimal.zero;
  }

  factory HomeDashboardSummary.fromJson(Map<String, dynamic> json) {
    final cashJson = json['cash_accounts'];
    final cashAccounts = cashJson is List
        ? cashJson.map((item) {
            final map = item as Map;
            return CashAccountSummary(
              id: map['id']?.toString() ?? '',
              name: map['name']?.toString() ?? '',
              kind: map['kind']?.toString() ?? '',
              balance: _decimal(map['balance']),
            );
          }).toList()
        : <CashAccountSummary>[];
    final vehicleCountsJson = json['vehicle_counts'];
    final vehicleCounts = vehicleCountsJson is Map
        ? {
            for (final entry in vehicleCountsJson.entries)
              entry.key.toString(): _int(entry.value),
          }
        : <String, int>{};

    return HomeDashboardSummary(
      todayDeliveriesCount: _int(json['today_deliveries_count']),
      todayDeliveriesTotal: _decimal(json['today_deliveries_total']),
      todayPaymentsCount: _int(json['today_payments_count']),
      todayPaymentsTotal: _decimal(json['today_payments_total']),
      customerOutstandingTotal: _decimal(json['customer_outstanding_total']),
      cashAccounts: cashAccounts,
      todayDumperDeliveriesCount: _int(json['today_dumper_deliveries_count']),
      todayGeneralDeliveriesCount: _int(json['today_general_deliveries_count']),
      todayGeneralServicesCount: _int(json['today_general_services_count']),
      activeCustomersCount: _int(json['active_customers_count']),
      vehicleCounts: vehicleCounts,
    );
  }

  static int _int(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;

  static Decimal _decimal(dynamic value) =>
      Decimal.tryParse(value?.toString() ?? '') ?? Decimal.zero;
}

enum HomeEntryType {
  delivery,
  payment,
  service,
  expense,
  purchase,
  diesel,
  handover,
}

class HomeEntry {
  const HomeEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.book,
    required this.occurredAt,
    required this.amount,
    required this.type,
  });

  final String id;
  final String title;
  final String subtitle;
  final String book;
  final DateTime occurredAt;
  final Decimal amount;
  final HomeEntryType type;

  bool get isPayment => type == HomeEntryType.payment;
}
