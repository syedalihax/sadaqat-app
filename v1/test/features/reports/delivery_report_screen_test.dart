import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sadaqat_app/features/reports/data/delivery_report.dart';
import 'package:sadaqat_app/features/reports/data/delivery_report_repository.dart';
import 'package:sadaqat_app/features/reports/providers/delivery_report_providers.dart';
import 'package:sadaqat_app/features/reports/ui/delivery_report_screen.dart';

void main() {
  testWidgets('shows database summary totals and vehicle driver rows', (
    tester,
  ) async {
    final repository = _FakeDeliveryReportRepository();
    await _openReport(tester, repository);

    expect(repository.periods.single, DeliveryReportPeriod.day(DateTime.now()));
    expect(find.text('Reports'), findsOneWidget);
    expect(find.text('Total billed'), findsOneWidget);
    expect(find.text('Rs. 160,000'), findsNWidgets(2));
    expect(find.text('Total paid'), findsOneWidget);
    expect(find.text('Rs. 1.50'), findsOneWidget);
    expect(find.text('Tractor 1'), findsOneWidget);
    expect(find.text('Driver: Driver One\n2 deliveries'), findsOneWidget);
    expect(find.text('3 loads'), findsOneWidget);
  });

  testWidgets('month mode requests the complete month from the repository', (
    tester,
  ) async {
    final repository = _FakeDeliveryReportRepository();
    await _openReport(tester, repository);
    final selectedDate = DateUtils.dateOnly(DateTime.now());

    await tester.tap(find.widgetWithText(ChoiceChip, 'Month'));
    await tester.pumpAndSettle();

    expect(repository.periods.last, DeliveryReportPeriod.month(selectedDate));
    expect(
      find.text(DateFormat('MMMM yyyy').format(selectedDate)),
      findsOneWidget,
    );
  });

  testWidgets('shows an offline error and retries the report request', (
    tester,
  ) async {
    final repository = _FakeDeliveryReportRepository()..shouldFail = true;
    await _openReport(tester, repository);

    expect(
      find.text('Could not load reports. Check your internet and try again.'),
      findsOneWidget,
    );
    repository.shouldFail = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Rs. 160,000'), findsNWidgets(2));
    expect(repository.periods.length, 2);
  });

  testWidgets('shows an empty state when the report has no deliveries', (
    tester,
  ) async {
    final repository = _FakeDeliveryReportRepository()
      ..report = DeliveryReport(
        deliveryCount: 0,
        totalLoads: 0,
        totalBilled: Decimal.zero,
        paymentCount: 0,
        totalPaid: Decimal.zero,
        vehicles: const [],
      );

    await _openReport(tester, repository);

    expect(find.text('No deliveries for this period.'), findsOneWidget);
    expect(find.text('Rs. 0'), findsNWidgets(2));
  });
}

Future<void> _openReport(
  WidgetTester tester,
  _FakeDeliveryReportRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        deliveryReportRepositoryProvider.overrideWithValue(repository),
      ],
      child: const MaterialApp(home: DeliveryReportScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

class _FakeDeliveryReportRepository implements DeliveryReportRepository {
  final List<DeliveryReportPeriod> periods = [];
  bool shouldFail = false;
  DeliveryReport report = DeliveryReport(
    deliveryCount: 2,
    totalLoads: 3,
    totalBilled: Decimal.fromInt(160000),
    paymentCount: 1,
    totalPaid: Decimal.parse('1.50'),
    vehicles: [
      VehicleDeliveryReport(
        vehicleId: 'vehicle-1',
        vehicleName: 'Tractor 1',
        driverName: 'Driver One',
        deliveryCount: 2,
        totalLoads: 3,
        totalBilled: Decimal.fromInt(160000),
      ),
    ],
  );

  @override
  Future<DeliveryReport> fetch(DeliveryReportPeriod period) async {
    periods.add(period);
    if (shouldFail) throw StateError('No internet.');
    return report;
  }
}
