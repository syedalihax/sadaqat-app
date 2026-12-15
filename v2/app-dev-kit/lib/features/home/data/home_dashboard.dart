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
  });

  final int todayDeliveriesCount;
  final Decimal todayDeliveriesTotal;
  final int todayPaymentsCount;
  final Decimal todayPaymentsTotal;
  final Decimal customerOutstandingTotal;
  final List<CashAccountSummary> cashAccounts;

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

    return HomeDashboardSummary(
      todayDeliveriesCount: _int(json['today_deliveries_count']),
      todayDeliveriesTotal: _decimal(json['today_deliveries_total']),
      todayPaymentsCount: _int(json['today_payments_count']),
      todayPaymentsTotal: _decimal(json['today_payments_total']),
      customerOutstandingTotal: _decimal(json['customer_outstanding_total']),
      cashAccounts: cashAccounts,
    );
  }

  static int _int(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;

  static Decimal _decimal(dynamic value) =>
      Decimal.tryParse(value?.toString() ?? '') ?? Decimal.zero;
}

class HomeEntry {
  const HomeEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isPayment,
  });

  final String id;
  final String title;
  final String subtitle;
  final Decimal amount;
  final bool isPayment;
}
