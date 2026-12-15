import 'package:decimal/decimal.dart';

class DeliveryReportSummary {
  const DeliveryReportSummary({
    required this.deliveryCount,
    required this.totalLoads,
    required this.totalBilled,
    required this.paymentCount,
    required this.totalPaid,
  });

  final int deliveryCount;
  final int totalLoads;
  final Decimal totalBilled;
  final int paymentCount;
  final Decimal totalPaid;

  factory DeliveryReportSummary.fromJson(Map<String, dynamic> json) {
    return DeliveryReportSummary(
      deliveryCount: int.parse(json['delivery_count'].toString()),
      totalLoads: int.parse(json['total_loads'].toString()),
      totalBilled: Decimal.parse(json['total_billed'].toString()),
      paymentCount: int.parse(json['payment_count'].toString()),
      totalPaid: Decimal.parse(json['total_paid'].toString()),
    );
  }
}
