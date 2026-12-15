import 'dart:convert';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:decimal/decimal.dart';

import 'package:sadaqat_app/features/auth/ui/login_screen.dart';
import 'package:sadaqat_app/features/home/data/home_dashboard.dart';
import 'package:sadaqat_app/features/customers/data/customer.dart';
import 'package:sadaqat_app/core/utils/business_dates.dart';
import 'package:sadaqat_app/features/reports/data/delivery_report_summary.dart';
import 'package:sadaqat_app/features/deliveries/data/delivery_repository.dart';
import 'package:sadaqat_app/features/deliveries/data/business_book_repository.dart';
import 'package:sadaqat_app/features/settings/ui/yard_settings_screen.dart';
import 'package:sadaqat_app/features/backup/data/csv_backup_file.dart';

void main() {
  testWidgets('Login screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: LoginScreen(),
          ),
        ),
      ),
    );

    expect(find.text('Log in Karein'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('Login requires email and password', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: LoginScreen(),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Login'));
    await tester.pump();

    expect(find.text('Email aur password likhein.'), findsOneWidget);
  });

  test('Home dashboard parser preserves decimal values', () {
    final summary = HomeDashboardSummary.fromJson({
      'today_deliveries_count': 2,
      'today_deliveries_total': '12500.50',
      'today_payments_count': 1,
      'today_payments_total': '3000.00',
      'customer_outstanding_total': '9542.25',
      'cash_accounts': [
        {
          'id': 'business-id',
          'name': 'Business/Owner',
          'kind': 'business',
          'balance': '1000.00',
        },
      ],
    });

    expect(summary.todayDeliveriesCount, 2);
    expect(summary.todayDeliveriesTotal, Decimal.parse('12500.50'));
    expect(summary.cashAccounts.single.balance, Decimal.parse('1000.00'));
  });

  test('Customer summary parser preserves account balances', () {
    final customer = CustomerSummary.fromJson({
      'customer_id': 'customer-1',
      'name': 'QA Customer',
      'phone': '03000000000',
      'is_active': true,
      'total_billed': '12500.50',
      'total_paid': '3000.00',
      'balance': '9500.50',
    });

    expect(customer.id, 'customer-1');
    expect(customer.balance, Decimal.parse('9500.50'));
  });

  test('Detailed report parser preserves database totals and breakdowns', () {
    final report = BusinessReportSummary.fromJson({
      'delivery_count': 3,
      'total_loads': 5,
      'total_billed': '12500.50',
      'payment_count': 2,
      'total_paid': '3000.00',
      'service_count': 1,
      'total_service_amount': '400.00',
      'purchase_count': 1,
      'total_purchases': '800.00',
      'diesel_count': 2,
      'total_diesel': '1500.00',
      'expense_count': 1,
      'total_expenses': '200.00',
      'vehicles': [
        {
          'vehicle_id': 'vehicle-1',
          'vehicle_name': 'Dumper',
          'driver_name': 'Syed Ahmed',
          'delivery_count': 2,
          'total_loads': 3,
          'total_billed': '10000.50',
          'service_count': 1,
          'total_service_amount': '400.00',
          'expense_count': 1,
          'total_expenses': '200.00',
        },
      ],
      'cash_accounts': [
        {
          'id': 'cash-1',
          'name': 'Driver Syed Ahmed',
          'kind': 'driver',
          'balance': '1200.00',
        },
      ],
    });

    expect(report.deliveryCount, 3);
    expect(report.totalLoads, 5);
    expect(report.totalBilled, Decimal.parse('12500.50'));
    expect(report.paymentCount, 2);
    expect(report.totalPaid, Decimal.parse('3000.00'));
    expect(report.totalServiceAmount, Decimal.parse('400.00'));
    expect(report.vehicles.single.totalBilled, Decimal.parse('10000.50'));
    expect(report.cashAccounts.single.balance, Decimal.parse('1200.00'));
  });

  test('Business dates clamp pre-2027 dates to the allowed start', () {
    expect(clampToBusinessDate(DateTime(2026, 12, 31)), earliestBusinessDate);
    expect(clampToBusinessDate(DateTime(2027, 2, 3)), DateTime(2027, 2, 3));
  });

  test('Delivery rate prefill prefers the item default unit', () {
    final item = DeliveryCatalogItem(
      id: 'ret-id',
      name: 'Ret',
      defaultUnit: 'redi',
      defaultRate: Decimal.parse('250'),
    );
    final rates = [
      DeliveryRate(
        id: 'dumper-rate',
        itemId: 'ret-id',
        itemName: 'Ret',
        unit: 'dumper',
        rate: Decimal.parse('24000'),
      ),
      DeliveryRate(
        id: 'redi-rate',
        itemId: 'ret-id',
        itemName: 'Ret',
        unit: 'redi',
        rate: Decimal.parse('300'),
      ),
    ];

    expect(prefilledDeliveryRate(item, rates)?.rate, Decimal.parse('300'));
  });

  test('Dumper and General books separate only dumper vehicles', () {
    expect(bookIncludesVehicleType(BusinessBookKind.dumper, 'dumper'), isTrue);
    expect(
      bookIncludesVehicleType(BusinessBookKind.dumper, 'tractor'),
      isFalse,
    );
    expect(
      bookIncludesVehicleType(BusinessBookKind.general, 'dumper'),
      isFalse,
    );
    expect(bookIncludesVehicleType(BusinessBookKind.general, null), isTrue);
  });

  test('Custom brick marks are trimmed and stored uppercase', () {
    expect(normalizeBrickMark('  nsr-786  '), 'NSR-786');
    expect(normalizeBrickMark('   '), isEmpty);
  });

  test('CSV cells preserve quotes and protect formula-like text', () {
    final bytes = encodeCsvRows(
      ['name', 'amount'],
      [
        {'name': 'Customer "A", Ltd', 'amount': 120.5},
        {'name': '=1+1', 'amount': -1},
        {'name': '-1+1', 'amount': -2},
      ],
    );

    expect(bytes.take(3), [0xef, 0xbb, 0xbf]);
    expect(
      utf8.decode(bytes.sublist(3)),
      '"name","amount"\r\n"Customer ""A"", Ltd","120.5"\r\n'
      '"\'=1+1","-1"\r\n"\'-1+1","-2"\r\n',
    );
  });
}
