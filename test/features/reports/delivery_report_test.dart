import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sadaqat_app/features/reports/data/delivery_report.dart';

void main() {
  test('builds a single-day period without a time component', () {
    final period = DeliveryReportPeriod.day(DateTime(2026, 12, 7, 18, 30));

    expect(period.startDate, DateTime(2026, 12, 7));
    expect(period.endDate, DateTime(2026, 12, 7));
    expect(period.isValid, isTrue);
  });

  test('includes every day in a leap-year month', () {
    final period = DeliveryReportPeriod.month(DateTime(2028, 2, 15));

    expect(period.startDate, DateTime(2028, 2, 1));
    expect(period.endDate, DateTime(2028, 2, 29));
  });

  test('parses database summary and vehicle totals exactly', () {
    final report = DeliveryReport.fromMap({
      'delivery_count': 2,
      'total_loads': 3,
      'total_billed': '160000.00',
      'payment_count': 1,
      'total_paid': '1.50',
      'vehicles': [
        {
          'vehicle_id': 'vehicle-1',
          'vehicle_name': 'Tractor 1',
          'driver_name': 'Driver One',
          'delivery_count': 2,
          'total_loads': 3,
          'total_billed': '160000.00',
        },
      ],
    });

    expect(report.deliveryCount, 2);
    expect(report.totalLoads, 3);
    expect(report.totalBilled, Decimal.parse('160000.00'));
    expect(report.paymentCount, 1);
    expect(report.totalPaid, Decimal.parse('1.50'));
    expect(report.vehicles.single.vehicleName, 'Tractor 1');
    expect(report.vehicles.single.totalBilled, Decimal.parse('160000.00'));
  });

  test('accepts unassigned vehicles and empty vehicle lists', () {
    final report = DeliveryReport.fromMap({
      'delivery_count': 1,
      'total_loads': 1,
      'total_billed': '2500',
      'payment_count': 0,
      'total_paid': '0',
      'vehicles': [
        {
          'vehicle_id': null,
          'vehicle_name': 'Unassigned',
          'driver_name': null,
          'delivery_count': 1,
          'total_loads': 1,
          'total_billed': '2500',
        },
      ],
    });

    expect(report.deliveryCount, 1);
    expect(report.totalBilled, Decimal.parse('2500'));
    expect(report.vehicles.single.vehicleId, isNull);
    expect(report.vehicles.single.driverName, isNull);
    expect(
      DeliveryReport.fromMap({
        'delivery_count': 0,
        'total_loads': 0,
        'total_billed': '0',
        'payment_count': 0,
        'total_paid': '0',
        'vehicles': [],
      }).vehicles,
      isEmpty,
    );
  });

  test('preserves the maximum database money value exactly', () {
    final report = DeliveryReport.fromMap({
      'delivery_count': 1,
      'total_loads': 1,
      'total_billed': '999999999999.99',
      'payment_count': 1,
      'total_paid': '999999999999.99',
      'vehicles': [],
    });

    expect(report.totalBilled, Decimal.parse('999999999999.99'));
    expect(report.totalPaid, Decimal.parse('999999999999.99'));
  });

  test('rejects invalid counts and malformed vehicle rows', () {
    expect(
      () => DeliveryReport.fromMap({
        'delivery_count': -1,
        'total_loads': 0,
        'total_billed': '0',
        'payment_count': 0,
        'total_paid': '0',
        'vehicles': [],
      }),
      throwsFormatException,
    );
    expect(
      () => VehicleDeliveryReport.fromMap({
        'vehicle_id': 42,
        'vehicle_name': 'Tractor 1',
        'driver_name': null,
        'delivery_count': 1,
        'total_loads': 1,
        'total_billed': '1',
      }),
      throwsFormatException,
    );
  });
}
