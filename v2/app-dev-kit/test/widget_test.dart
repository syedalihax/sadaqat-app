// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:decimal/decimal.dart';

import 'package:sadaqat_app/features/auth/ui/login_screen.dart';
import 'package:sadaqat_app/features/home/data/home_dashboard.dart';
import 'package:sadaqat_app/features/customers/data/customer.dart';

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
}
