import 'dart:async';
import 'dart:convert';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:decimal/decimal.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:sadaqat_app/features/auth/data/auth_repository.dart';
import 'package:sadaqat_app/features/auth/providers/auth_providers.dart';
import 'package:sadaqat_app/features/auth/ui/login_screen.dart';
import 'package:sadaqat_app/features/auth/ui/password_reset_screen.dart';
import 'package:sadaqat_app/app/router.dart';
import 'package:sadaqat_app/app/shell_screen.dart';
import 'package:sadaqat_app/features/home/data/home_dashboard.dart';
import 'package:sadaqat_app/features/home/providers/home_providers.dart';
import 'package:sadaqat_app/features/home/ui/home_screen.dart';
import 'package:sadaqat_app/features/customers/data/customer.dart';
import 'package:sadaqat_app/core/utils/business_dates.dart';
import 'package:sadaqat_app/features/reports/data/delivery_report_summary.dart';
import 'package:sadaqat_app/features/deliveries/data/delivery_repository.dart';
import 'package:sadaqat_app/features/deliveries/data/business_book_repository.dart';
import 'package:sadaqat_app/features/deliveries/ui/delivery_book_screen.dart';
import 'package:sadaqat_app/features/settings/ui/yard_settings_screen.dart';
import 'package:sadaqat_app/features/backup/data/csv_backup_file.dart';
import 'package:sadaqat_app/features/cash/data/cash_repository.dart';
import 'package:sadaqat_app/core/widgets/app_notification.dart';
import 'package:sadaqat_app/l10n/generated/app_localizations.dart';
import 'package:sadaqat_app/core/utils/formatters.dart';

Widget _localizedApp(Widget child) => ProviderScope(
  child: MaterialApp(
    locale: const Locale('ur'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Directionality(textDirection: TextDirection.rtl, child: child),
  ),
);

void main() {
  test('business dates stay dynamic and preserve yesterday', () {
    final now = DateTime.now();
    final today = clampToBusinessDate(now);
    final yesterday = clampToBusinessDate(
      now.subtract(const Duration(days: 1)),
    );

    expect(today.year, now.year);
    expect(today.month, now.month);
    expect(today.day, now.day);
    expect(yesterday.year, now.subtract(const Duration(days: 1)).year);
    expect(yesterday.month, now.subtract(const Duration(days: 1)).month);
    expect(yesterday.day, now.subtract(const Duration(days: 1)).day);
  });

  testWidgets('Home shell shows the four bilingual Stitch destinations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _localizedApp(
        const AppShell(
          currentLocation: '/home',
          child: Scaffold(body: Center(child: Text('Dashboard'))),
        ),
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Handover'), findsOneWidget);
    expect(find.text('Payment'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);
    expect(find.text('حوالگی'), findsOneWidget);
    expect(find.text('وصولی'), findsOneWidget);
    expect(find.text('ڈمپر'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dumper book renders live cash, daily totals and Urdu records', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(380, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final snapshot = _dumperBookSnapshot();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          businessBookRepositoryProvider.overrideWithValue(
            _FakeBusinessBookRepository(snapshot),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('ur'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const BusinessBookScreen(kind: BusinessBookKind.dumper),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dumper Book'), findsOneWidget);
    expect(find.text('Rs. 18,500'), findsOneWidget);
    expect(find.text('4 لوڈ'), findsOneWidget);
    expect(find.textContaining('3,200'), findsOneWidget);
    await tester.ensureVisible(find.textContaining('حاجی اکبر'));
    expect(find.text('حاجی اکبر - 2 ڈمپر ریت'), findsOneWidget);
    expect(find.text('ڈمپر لوڈ'), findsOneWidget);
    expect(find.textContaining('1 جنوری 2027'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(
      find.byKey(const ValueKey('dumper-cash-visibility')),
    );
    await tester.tap(find.byKey(const ValueKey('dumper-cash-visibility')));
    await tester.pumpAndSettle();
    expect(find.text('Rs. ••••••'), findsOneWidget);
    expect(find.text('Rs. 18,500'), findsNothing);
  });

  testWidgets('Dumper book action cards open the correct destinations', (
    WidgetTester tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/dumper',
      routes: [
        GoRoute(
          path: '/dumper',
          builder: (context, state) =>
              const BusinessBookScreen(kind: BusinessBookKind.dumper),
        ),
        GoRoute(
          path: '/deliveries/new',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('New load destination'))),
        ),
        GoRoute(
          path: '/operations',
          builder: (context, state) => Scaffold(
            body: Center(
              child: Text('Operations tab ${state.uri.queryParameters['tab']}'),
            ),
          ),
        ),
        GoRoute(
          path: '/cash',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Handover destination'))),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          businessBookRepositoryProvider.overrideWithValue(
            _FakeBusinessBookRepository(_dumperBookSnapshot()),
          ),
        ],
        child: MaterialApp.router(
          locale: const Locale('ur'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('dumper-action-new-load')),
    );
    await tester.tap(find.byKey(const ValueKey('dumper-action-new-load')));
    await tester.pumpAndSettle();
    expect(find.text('New load destination'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('dumper-action-expenses')),
    );
    await tester.tap(find.byKey(const ValueKey('dumper-action-expenses')));
    await tester.pumpAndSettle();
    expect(find.text('Operations tab 2'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('dumper-action-handover')),
    );
    await tester.tap(find.byKey(const ValueKey('dumper-action-handover')));
    await tester.pumpAndSettle();
    expect(find.text('Handover destination'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('App notifications use the custom top popup', (
    WidgetTester tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (contextFromPage) {
            context = contextFromPage;
            return const Scaffold(body: Center(child: Text('Page content')));
          },
        ),
      ),
    );

    AppNotification.show(
      context,
      'Saved successfully.',
      type: AppNotificationType.success,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    final popup = find.byKey(const ValueKey('appNotification'));
    expect(popup, findsOneWidget);
    expect(find.text('Saved successfully.'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(tester.getTopLeft(popup).dy, lessThan(100));

    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    expect(popup, findsNothing);
  });

  testWidgets('Login screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(_localizedApp(const LoginScreen()));

    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('Sadaqat Suppliers'), findsOneWidget);
    expect(find.text('صداقت میٹریل سپلائرز'), findsOneWidget);
    expect(find.text('Version 2.0'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('پاس ورڈ یاد نہیں؟'), findsOneWidget);
    expect(find.byKey(const ValueKey('loginButton')), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Private Business App? Contact Owner'), findsNothing);
    expect(find.text('گوگل لاگ ان ابھی ترتیب نہیں دیا گیا۔'), findsNothing);
  });

  testWidgets('Google sign-in reports missing client configuration', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_localizedApp(const LoginScreen()));

    await tester.tap(find.text('Continue with Google'));
    await tester.pump();

    expect(
      find.text(
        'گوگل لاگ ان کے لیے Google OAuth اور Supabase Google provider مکمل ترتیب نہیں ہے۔',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Login matches the reference phone dimensions', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(450, 1020);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_localizedApp(const LoginScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.textContaining('All Rights Reserved.'), findsOneWidget);
    final card = tester.getRect(find.byKey(const ValueKey('loginCard')));
    final copyright = tester.getRect(
      find.textContaining('All Rights Reserved.'),
    );
    expect(card.top, greaterThan(250));
    expect(card.top, lessThan(390));
    expect(card.width, greaterThan(390));
    expect(card.width, lessThan(420));
    expect(card.bottom, greaterThan(620));
    expect(card.bottom, lessThan(820));
    expect(copyright.top, greaterThan(960));
    expect(copyright.top, lessThan(1000));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login remains scrollable on a small phone', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(340, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_localizedApp(const LoginScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Continue with Google'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login requires email and password', (WidgetTester tester) async {
    await tester.pumpWidget(_localizedApp(const LoginScreen()));

    await tester.tap(find.byKey(const ValueKey('loginButton')));
    await tester.pump();

    expect(find.text('ای میل اور پاس ورڈ درج کریں۔'), findsOneWidget);
  });

  testWidgets('Login shows the Supabase password reset error detail', (
    WidgetTester tester,
  ) async {
    final repository = _PasswordResetFailureRepository();
    addTearDown(repository.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          locale: const Locale('ur'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: LoginScreen(),
          ),
        ),
      ),
    );

    await tester.enterText(
      find.byType(TextField).first,
      'syedalihax@gmail.com',
    );
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('پاس ورڈ ری سیٹ ای میل نہیں بھیجی جا سکی۔'),
      findsOneWidget,
    );
    expect(find.textContaining('redirect URL is not allowed'), findsOneWidget);
  });

  testWidgets('Password reset rejects mismatched passwords', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_localizedApp(const PasswordResetScreen()));

    await tester.enterText(find.byType(TextField).first, 'secret1');
    await tester.enterText(find.byType(TextField).last, 'secret2');
    await tester.tap(find.text('Update Password (پاس ورڈ محفوظ کریں)'));
    await tester.pump();

    expect(find.text('دونوں پاس ورڈ ایک جیسے نہیں ہیں۔'), findsOneWidget);
  });

  test(
    'Auth refresh tracks password recovery until the password is updated',
    () async {
      final events = StreamController<AuthState>.broadcast();
      final notifier = AuthRefreshNotifier(events.stream);

      events.add(const AuthState(AuthChangeEvent.passwordRecovery, null));
      await Future<void>.delayed(Duration.zero);
      expect(notifier.isPasswordRecovery, isTrue);

      events.add(const AuthState(AuthChangeEvent.userUpdated, null));
      await Future<void>.delayed(Duration.zero);
      expect(notifier.isPasswordRecovery, isFalse);

      notifier.dispose();
      await events.close();
    },
  );

  testWidgets('Home follows the requested dashboard without owner cash', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(340, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final summary = HomeDashboardSummary.fromJson({
      'today_deliveries_count': 11,
      'today_deliveries_total': '180000',
      'today_payments_count': 6,
      'today_payments_total': '92500',
      'customer_outstanding_total': '540000',
      'cash_accounts': [
        {
          'id': 'owner',
          'name': 'Business/Owner',
          'kind': 'business',
          'balance': '990000',
        },
        {
          'id': 'driver',
          'name': 'Driver Syed Ahmed',
          'kind': 'driver',
          'balance': '24200',
        },
      ],
      'today_dumper_deliveries_count': 4,
      'today_general_deliveries_count': 7,
      'today_general_services_count': 2,
      'active_customers_count': 18,
      'vehicle_counts': {'dumper': 4, 'tractor': 7, 'loader': 2},
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeDashboardProvider.overrideWith((ref) async => summary),
          homeEntriesProvider.overrideWith(
            (ref) async => [
              for (var index = 1; index <= 5; index++)
                HomeEntry(
                  id: 'entry-$index',
                  title: 'Entry $index',
                  subtitle: '',
                  book: 'dumper',
                  occurredAt: DateTime(2026, 12, 12, index),
                  amount: Decimal.fromInt(index * 1000),
                  type: HomeEntryType.delivery,
                ),
            ],
          ),
          homeDisplayNameProvider.overrideWith((ref) async => 'سید علی'),
        ],
        child: MaterialApp(
          locale: const Locale('ur'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: HomeScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Books'), findsOneWidget);
    expect(find.text('کھاتے'), findsOneWidget);
    expect(find.text('Dumper Book'), findsOneWidget);
    expect(find.text('General Book'), findsOneWidget);
    expect(find.text('Customers'), findsOneWidget);
    expect(find.text('Business Operations'), findsOneWidget);
    expect(find.text("Today's Entries"), findsOneWidget);
    expect(find.text('Rs. 92,500'), findsOneWidget);
    expect(find.text('مالک کیش'), findsNothing);
    expect(find.text('روپے 9,90,000'), findsNothing);
    expect(find.text('روپے 24,200'), findsNothing);
    expect(find.text('Entry 4'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('toggleBalance')));
    await tester.pump();
    expect(find.text('Rs. ••••••'), findsOneWidget);

    final viewAll = find.text('View All');
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(viewAll, 300, scrollable: scrollable);
    await tester.pumpAndSettle();
    await tester.tap(viewAll);
    await tester.pumpAndSettle();
    expect(find.text('Entry 4'), findsOneWidget);
    expect(find.text('Show Less'), findsOneWidget);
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
          'id': 'driver-id',
          'name': 'Driver Syed Ahmed',
          'kind': 'driver',
          'balance': '1000.00',
        },
      ],
      'today_dumper_deliveries_count': 1,
      'today_general_deliveries_count': 1,
      'today_general_services_count': 2,
      'active_customers_count': 3,
      'vehicle_counts': {'dumper': 1, 'tractor': 2, 'loader': 3},
    });

    expect(summary.todayDeliveriesCount, 2);
    expect(summary.todayDeliveriesTotal, Decimal.parse('12500.50'));
    expect(summary.cashAccounts.single.balance, Decimal.parse('1000.00'));
    expect(summary.driverCashBalance, Decimal.parse('1000.00'));
    expect(summary.todayDumperDeliveriesCount, 1);
    expect(summary.todayGeneralDeliveriesCount, 1);
    expect(summary.todayGeneralServicesCount, 2);
    expect(summary.activeCustomersCount, 3);
    expect(summary.vehicleCounts['loader'], 3);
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

  test('Business dates preserve today and yesterday dynamically', () {
    expect(clampToBusinessDate(DateTime(2026, 12, 31)), DateTime(2026, 12, 31));
    expect(clampToBusinessDate(DateTime(2026, 12, 18)), DateTime(2026, 12, 18));
    expect(clampToBusinessDate(DateTime(1999, 12, 31)), earliestBusinessDate);
  });

  test('Urdu money, dates, and times use approved formats', () {
    expect(formatMoney(Decimal.parse('142000.50')), 'روپے 1,42,000.5');
    expect(formatMoney(Decimal.parse('-1234567.50')), 'روپے -12,34,567.5');
    expect(formatUrduDate(DateTime(2026, 12, 12)), 'ہفتہ، 12 دسمبر 2026');
    expect(formatShortUrduDate(DateTime(2026, 12, 12)), '12 دسمبر');
    expect(formatDateInput(DateTime(2027, 1, 2)), '02/01/2027');
    expect(formatUrduTime(DateTime(2026, 12, 12, 13, 10)), '1:10 دوپہر');
    expect(formatUrduTime(DateTime(2026, 12, 12, 11, 59)), '11:59 صبح');
    expect(formatUrduTime(DateTime(2026, 12, 12, 12)), '12:00 دوپہر');
    expect(formatUrduTime(DateTime(2026, 12, 12, 16)), '4:00 شام');
    expect(formatUrduTime(DateTime(2026, 12, 12, 19)), '7:00 رات');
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

  test('Cash transfer receipt requires a balanced pair of ledger entries', () {
    final transfer = CashTransferRecord.fromEntries('transfer-1', [
      {
        'reference_id': 'transfer-1',
        'entry_type': 'transfer_out',
        'amount': '250.50',
        'direction': -1,
        'occurred_at': '2027-01-02T10:00:00Z',
        'cash_account_id': 'business',
        'cash_accounts': {'name': 'Business/Owner'},
      },
      {
        'reference_id': 'transfer-1',
        'entry_type': 'transfer_in',
        'amount': '250.50',
        'direction': 1,
        'occurred_at': '2027-01-02T10:00:00Z',
        'cash_account_id': 'driver',
        'cash_accounts': {'name': 'Driver Syed Ahmed'},
      },
    ]);

    expect(transfer.amount, Decimal.parse('250.50'));
    expect(transfer.fromAccount, 'Business/Owner');
    expect(transfer.toAccount, 'Driver Syed Ahmed');
    expect(
      () => CashTransferRecord.fromEntries('transfer-1', [
        {
          'reference_id': 'transfer-1',
          'entry_type': 'transfer_out',
          'amount': '250',
          'direction': -1,
          'occurred_at': '2027-01-02T10:00:00Z',
          'cash_account_id': 'business',
          'cash_accounts': {'name': 'Business/Owner'},
        },
        {
          'reference_id': 'transfer-1',
          'entry_type': 'transfer_in',
          'amount': '249',
          'direction': 1,
          'occurred_at': '2027-01-02T10:00:00Z',
          'cash_account_id': 'driver',
          'cash_accounts': {'name': 'Driver Syed Ahmed'},
        },
      ]),
      throwsStateError,
    );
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

class _PasswordResetFailureRepository extends AuthRepository {
  factory _PasswordResetFailureRepository() {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'test-anon-key',
    );
    return _PasswordResetFailureRepository._(client);
  }

  _PasswordResetFailureRepository._(this.client) : super(client);

  final SupabaseClient client;

  void dispose() => client.auth.stopAutoRefresh();

  @override
  Future<void> resetPassword({required String email}) async {
    throw AuthException('redirect URL is not allowed');
  }
}

BusinessBookSnapshot _dumperBookSnapshot() => BusinessBookSnapshot(
  cashAccountName: 'Driver Syed Ahmed',
  cashBalance: Decimal.parse('18500'),
  todayLoads: 4,
  todayCashSpent: Decimal.parse('3200'),
  todayWorkTotal: Decimal.parse('29200'),
  records: [
    BusinessBookRecord(
      id: 'delivery-1',
      kind: BusinessBookRecordKind.delivery,
      occurredAt: DateTime(2027, 1, 1, 9),
      title: 'حاجی اکبر',
      detail: 'Ret · Dumper · 2 loads',
      amount: Decimal.parse('28000'),
    ),
    BusinessBookRecord(
      id: 'payment-1',
      kind: BusinessBookRecordKind.payment,
      occurredAt: DateTime(2027, 1, 1, 10),
      title: 'Payment · کوئٹہ بلڈرز',
      detail: 'Cash',
      amount: Decimal.parse('12500'),
      direction: 1,
    ),
  ],
);

class _FakeBusinessBookRepository implements BusinessBookRepository {
  const _FakeBusinessBookRepository(this.snapshot);

  final BusinessBookSnapshot snapshot;

  @override
  Future<BusinessBookSnapshot> fetch({
    required BusinessBookKind kind,
    required DateTime start,
    required DateTime end,
  }) async => snapshot;
}
