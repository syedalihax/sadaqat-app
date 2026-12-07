import 'package:decimal/decimal.dart';

import '../../../core/money.dart';

class DeliveryReportPeriod {
  const DeliveryReportPeriod({required this.startDate, required this.endDate});

  factory DeliveryReportPeriod.day(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    return DeliveryReportPeriod(startDate: day, endDate: day);
  }

  factory DeliveryReportPeriod.month(DateTime date) {
    final start = DateTime(date.year, date.month);
    final end = DateTime(date.year, date.month + 1, 0);
    return DeliveryReportPeriod(startDate: start, endDate: end);
  }

  final DateTime startDate;
  final DateTime endDate;

  bool get isValid => !startDate.isAfter(endDate);

  @override
  bool operator ==(Object other) =>
      other is DeliveryReportPeriod &&
      other.startDate == startDate &&
      other.endDate == endDate;

  @override
  int get hashCode => Object.hash(startDate, endDate);
}

class DeliveryReport {
  const DeliveryReport({
    required this.deliveryCount,
    required this.totalLoads,
    required this.totalBilled,
    required this.paymentCount,
    required this.totalPaid,
    required this.vehicles,
  });

  final int deliveryCount;
  final int totalLoads;
  final Decimal totalBilled;
  final int paymentCount;
  final Decimal totalPaid;
  final List<VehicleDeliveryReport> vehicles;

  factory DeliveryReport.fromMap(Map<String, dynamic> row) {
    final vehicleRows = row['vehicles'];
    if (vehicleRows is! List) {
      throw const FormatException('Invalid report vehicle list.');
    }

    return DeliveryReport(
      deliveryCount: _parseCount(row['delivery_count']),
      totalLoads: _parseCount(row['total_loads']),
      totalBilled: _parseAmount(row['total_billed']),
      paymentCount: _parseCount(row['payment_count']),
      totalPaid: _parseAmount(row['total_paid']),
      vehicles: vehicleRows
          .map((vehicle) {
            if (vehicle is! Map) {
              throw const FormatException('Invalid vehicle report row.');
            }
            return VehicleDeliveryReport.fromMap(
              Map<String, dynamic>.from(vehicle),
            );
          })
          .toList(growable: false),
    );
  }
}

class VehicleDeliveryReport {
  const VehicleDeliveryReport({
    required this.vehicleId,
    required this.vehicleName,
    required this.driverName,
    required this.deliveryCount,
    required this.totalLoads,
    required this.totalBilled,
  });

  final String? vehicleId;
  final String vehicleName;
  final String? driverName;
  final int deliveryCount;
  final int totalLoads;
  final Decimal totalBilled;

  factory VehicleDeliveryReport.fromMap(Map<String, dynamic> row) {
    final vehicleId = row['vehicle_id'];
    final vehicleName = row['vehicle_name'];
    final driverName = row['driver_name'];
    if ((vehicleId != null && vehicleId is! String) ||
        vehicleName is! String ||
        (driverName != null && driverName is! String)) {
      throw const FormatException('Invalid vehicle report values.');
    }
    final parsedVehicleId = vehicleId is String ? vehicleId : null;
    final parsedDriverName = driverName is String ? driverName : null;

    return VehicleDeliveryReport(
      vehicleId: parsedVehicleId,
      vehicleName: vehicleName,
      driverName: parsedDriverName,
      deliveryCount: _parseCount(row['delivery_count']),
      totalLoads: _parseCount(row['total_loads']),
      totalBilled: _parseAmount(row['total_billed']),
    );
  }
}

int _parseCount(Object? value) {
  if (value is! num || !value.isFinite || value < 0 || value % 1 != 0) {
    throw const FormatException('Invalid report count.');
  }
  return value.toInt();
}

Decimal _parseAmount(Object? value) {
  if (value == null) {
    throw const FormatException('Invalid report amount.');
  }
  final amount = parseMoney(value);
  if (amount < Decimal.zero) {
    throw const FormatException('Invalid report amount.');
  }
  return amount;
}
