import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sadaqat_app/features/customers/data/customer_account.dart';
import 'package:sadaqat_app/features/customers/data/customer_account_repository.dart';
import 'package:sadaqat_app/features/customers/data/customer_balance.dart';
import 'package:sadaqat_app/features/customers/providers/customer_account_providers.dart';
import 'package:sadaqat_app/features/customers/providers/customer_providers.dart';
import 'package:sadaqat_app/features/customers/ui/customer_account_screen.dart';
import 'package:sadaqat_app/features/deliveries/data/delivery_repository.dart';
import 'package:sadaqat_app/features/deliveries/providers/delivery_providers.dart';
import 'package:sadaqat_app/features/payments/data/customer_payment.dart';
import 'package:sadaqat_app/features/payments/data/payment_allocation.dart';
import 'package:sadaqat_app/features/payments/data/payment_repository.dart';
import 'package:sadaqat_app/features/payments/providers/payment_providers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test(
    'date-range provider passes inclusive bounds to the repository',
    () async {
      final repository = _FakeCustomerAccountRepository(_account());
      final container = ProviderContainer(
        overrides: [
          customerAccountRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      final dateRange = CustomerAccountDateRange(
        customerId: _customer.id,
        startDate: DateTime(2026, 12, 3),
        endDate: DateTime(2026, 12, 6),
      );

      await container.read(customerAccountDateRangeProvider(dateRange).future);

      expect(repository.requestedCustomerId, _customer.id);
      expect(repository.requestedStartDate, dateRange.startDate);
      expect(repository.requestedEndDate, dateRange.endDate);
    },
  );

  testWidgets('hides old totals while refreshing the account', (
    WidgetTester tester,
  ) async {
    final refreshedAccount = Completer<CustomerAccount>();
    var fetchCount = 0;
    final container = ProviderContainer(
      overrides: [
        customerAccountProvider(_customer.id).overrideWith((ref) async {
          fetchCount++;
          if (fetchCount == 1) return _account();
          return refreshedAccount.future;
        }),
        customerListSnapshotProvider.overrideWith(
          _TestCustomerListNotifier.new,
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(customerAccountProvider(_customer.id).future);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: CustomerAccountScreen(
            customer: _customer,
            onAddPayment: (customer) async => null,
            onEditDelivery: (customer, delivery) async => null,
            onCreateBill: (account, dateRange) async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Rs. 160,000'), findsOneWidget);

    container.invalidate(customerAccountProvider(_customer.id));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Rs. 160,000'), findsNothing);

    refreshedAccount.complete(
      CustomerAccount(
        customerId: _customer.id,
        name: _customer.name,
        totalBilled: Decimal.parse('162500.00'),
        totalPaid: Decimal.parse('100000.00'),
        balance: Decimal.parse('62500.00'),
        deliveries: _account().deliveries,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Rs. 162,500'), findsOneWidget);
  });

  testWidgets('refreshes database totals after adding a payment', (
    WidgetTester tester,
  ) async {
    var accountFetches = 0;
    final container = ProviderContainer(
      overrides: [
        customerAccountProvider(_customer.id).overrideWith((ref) async {
          accountFetches++;
          if (accountFetches == 1) return _account();
          return CustomerAccount(
            customerId: _customer.id,
            name: _customer.name,
            totalBilled: Decimal.parse('160000'),
            totalPaid: Decimal.parse('125000'),
            balance: Decimal.parse('35000'),
            deliveries: _account().deliveries,
            payments: [
              CustomerPayment(
                id: 'payment-1',
                paymentDate: DateTime(2026, 12, 7),
                amount: Decimal.parse('25000'),
                method: 'Cash',
              ),
            ],
          );
        }),
        customerListSnapshotProvider.overrideWith(
          _TestCustomerListNotifier.new,
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(customerAccountProvider(_customer.id).future);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: CustomerAccountScreen(
            customer: _customer,
            onAddPayment: (customer) async => true,
            onEditDelivery: (customer, delivery) async => null,
            onCreateBill: (account, dateRange) async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Rs. 100,000'), findsOneWidget);

    await tester.tap(find.byKey(const Key('addPaymentButton')));
    await tester.pumpAndSettle();

    expect(accountFetches, 2);
    expect(find.text('Rs. 125,000'), findsOneWidget);
    expect(find.text('Rs. 35,000'), findsOneWidget);
    expect(find.text('Rs. 25,000'), findsOneWidget);
  });

  testWidgets('shows database totals and newest delivery first', (
    WidgetTester tester,
  ) async {
    final account = _account();
    await _openAccount(tester, account: account);

    expect(find.byKey(const Key('accountTotalbilled')), findsOneWidget);
    expect(find.byKey(const Key('accountTotalpaid')), findsOneWidget);
    expect(find.byKey(const Key('accountBalance')), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Ret'), 100);
    final newerY = tester.getTopLeft(find.text('Brick')).dy;
    final olderY = tester.getTopLeft(find.text('Ret')).dy;
    expect(newerY, lessThan(olderY));
  });

  testWidgets('shows payment details and offers the add-payment action', (
    WidgetTester tester,
  ) async {
    CustomerBalance? selectedCustomer;
    await _openAccount(
      tester,
      account: _account(
        payments: [
          CustomerPayment(
            id: 'payment-1',
            paymentDate: DateTime(2026, 12, 6),
            amount: Decimal.fromInt(2500),
            method: 'Cash',
            notes: 'Received at shop',
          ),
        ],
      ),
      onAddPayment: (customer) async {
        selectedCustomer = customer;
        return null;
      },
    );

    expect(find.text('Payments'), findsOneWidget);
    expect(find.text('Rs. 2,500'), findsOneWidget);
    expect(find.text('06/12/2026 • Cash • Received at shop'), findsOneWidget);
    await tester.tap(find.byKey(const Key('addPaymentButton')));
    await tester.pumpAndSettle();
    expect(selectedCustomer?.id, _customer.id);
  });

  testWidgets('corrects an allocation with a reason and keeps its history', (
    WidgetTester tester,
  ) async {
    final repository = _FakePaymentRepository();
    final payment = CustomerPayment(
      id: 'payment-1',
      paymentDate: DateTime(2026, 12, 6),
      amount: Decimal.fromInt(100),
      method: 'Cash',
      allocations: [
        CustomerPaymentAllocation(
          id: 'allocation-1',
          deliveryId: 'newer',
          amount: Decimal.fromInt(100),
        ),
      ],
      unallocatedAmount: Decimal.zero,
    );
    await _openAccount(
      tester,
      account: _account(
        payments: [payment],
      ),
      paymentRepository: repository,
    );

    await tester.ensureVisible(find.byKey(const Key('correctPaymentAllocation-allocation-1')));
    await tester.tap(
      find.byKey(const Key('correctPaymentAllocation-allocation-1')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveAllocationCorrectionButton')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a correction reason.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('allocationCorrectionReasonField')),
      'Customer specified another delivery',
    );
    await tester.tap(find.byKey(const Key('saveAllocationCorrectionButton')));
    await tester.pumpAndSettle();

    expect(repository.replacedAllocationId, 'allocation-1');
    expect(repository.replacementDeliveryId, 'older');
    expect(repository.correctionReason, 'Customer specified another delivery');
  });

  testWidgets('passes the account to bill generation', (
    WidgetTester tester,
  ) async {
    final account = _account();
    CustomerAccount? selectedAccount;
    CustomerAccountDateRange? selectedRange;
    await _openAccount(
      tester,
      account: account,
      onCreateBill: (billAccount, dateRange) async {
        selectedAccount = billAccount;
        selectedRange = dateRange;
      },
    );

    await tester.tap(find.byKey(const Key('createBillButton')));
    await tester.pumpAndSettle();

    expect(selectedAccount, same(account));
    expect(selectedRange, isNull);
  });

  testWidgets('authenticated users can see the delivery soft-delete action', (
    WidgetTester tester,
  ) async {
    await _openAccount(tester, account: _account());

    expect(find.byKey(const Key('deleteDeliverynewer')), findsOneWidget);
    expect(find.byKey(const Key('editDeliverynewer')), findsOneWidget);
  });

  testWidgets('shows zero totals and an empty delivery state', (
    WidgetTester tester,
  ) async {
    final account = CustomerAccount(
      customerId: _customer.id,
      name: _customer.name,
      totalBilled: Decimal.zero,
      totalPaid: Decimal.zero,
      balance: Decimal.zero,
      deliveries: const [],
    );
    await _openAccount(tester, account: account);

    expect(find.text('No deliveries for this customer yet.'), findsOneWidget);
    expect(find.text('Rs. 0'), findsNWidgets(3));
  });

  testWidgets('authenticated user confirms a soft delete before saving', (
    WidgetTester tester,
  ) async {
    final repository = _FakeDeliveryRepository();
    await _openAccount(
      tester,
      account: _account(),
      deliveryRepository: repository,
    );

    await tester.scrollUntilVisible(
      find.byKey(const Key('deleteDeliverynewer')),
      100,
    );
    await tester.tap(find.byKey(const Key('deleteDeliverynewer')));
    await tester.pumpAndSettle();
    expect(find.text('Remove this delivery?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirmDeleteDeliveryButton')));
    await tester.pumpAndSettle();

    expect(repository.deletedId, 'newer');
  });

  testWidgets('authenticated user can restore a removed delivery', (
    WidgetTester tester,
  ) async {
    final repository = _FakeDeliveryRepository();
    await _openAccount(
      tester,
      account: _account(),
      deliveryRepository: repository,
      removedDeliveries: [_removedDelivery()],
    );

    await tester.scrollUntilVisible(
      find.byKey(const Key('toggleRemovedDeliveriesButton')),
      100,
    );
    await tester.tap(find.byKey(const Key('toggleRemovedDeliveriesButton')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('restoreDeliveryremoved')),
      100,
    );
    await tester.drag(find.byType(ListView), const Offset(0, -180));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('restoreDeliveryremoved')), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('restoreDeliveryremoved')))
          .onPressed,
      isNotNull,
    );

    await tester.tap(find.byKey(const Key('restoreDeliveryremoved')));
    await tester.pumpAndSettle();

    expect(repository.restoredId, 'removed');
  });
}

Future<void> _openAccount(
  WidgetTester tester, {
  required CustomerAccount account,
  _FakeDeliveryRepository? deliveryRepository,
  List<CustomerAccountDelivery> removedDeliveries = const [],
  Future<bool?> Function(CustomerBalance customer)? onAddPayment,
  Future<void> Function(
    CustomerAccount account,
    CustomerAccountDateRange? dateRange,
  )?
  onCreateBill,
  PaymentRepository? paymentRepository,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        customerAccountRepositoryProvider.overrideWithValue(
          _FakeCustomerAccountRepository(account),
        ),
        deliveryRepositoryProvider.overrideWithValue(
          deliveryRepository ?? _FakeDeliveryRepository(),
        ),
        removedCustomerDeliveriesProvider(_customer.id)
            .overrideWith((ref) async => removedDeliveries),
        customerListSnapshotProvider.overrideWith(
          _TestCustomerListNotifier.new,
        ),
        if (paymentRepository != null)
          paymentRepositoryProvider.overrideWithValue(paymentRepository),
      ],
      child: MaterialApp(
        home: CustomerAccountScreen(
          customer: _customer,
          onAddPayment: onAddPayment ?? (customer) async => null,
          onEditDelivery: (customer, delivery) async => null,
          onCreateBill: onCreateBill ?? (account, dateRange) async {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

CustomerAccount _account({
  List<CustomerPayment> payments = const [],
  List<CustomerAccountDelivery>? deliveries,
}) =>
    CustomerAccount(
      customerId: _customer.id,
      name: _customer.name,
      totalBilled: Decimal.parse('160000.00'),
      totalPaid: Decimal.parse('100000.00'),
      balance: Decimal.parse('60000.00'),
      payments: payments,
      deliveries: deliveries ?? [
        CustomerAccountDelivery(
          id: 'newer',
          deliveryDate: DateTime(2026, 12, 6),
          itemId: 'item-brick',
          itemName: 'Brick',
          loads: 2,
          quantity: Decimal.fromInt(4000),
          unit: 'brick',
          rate: Decimal.fromInt(20),
          total: Decimal.parse('160000.00'),
          outstandingAmount: Decimal.parse('160000.00'),
        ),
        CustomerAccountDelivery(
          id: 'older',
          deliveryDate: DateTime(2026, 12, 5),
          itemId: 'item-ret',
          itemName: 'Ret',
          loads: 1,
          quantity: Decimal.fromInt(1),
          unit: 'zarang',
          rate: Decimal.fromInt(300),
          total: Decimal.fromInt(300),
          outstandingAmount: Decimal.fromInt(300),
        ),
      ],
    );

class _FakePaymentRepository extends PaymentRepository {
    _FakePaymentRepository() : super(_createClient());

    String? replacedAllocationId;
    String? replacementDeliveryId;
    String? correctionReason;

    @override
    Future<PaymentAllocationResult> replaceAllocation({
      required String reversalId,
      required String allocationId,
      required String replacementDeliveryId,
      required String reason,
    }) async {
      replacedAllocationId = allocationId;
      this.replacementDeliveryId = replacementDeliveryId;
      correctionReason = reason;
      return PaymentAllocationResult(
        paymentId: 'payment-1',
        amount: Decimal.fromInt(100),
        allocatedAmount: Decimal.fromInt(100),
        unallocatedAmount: Decimal.zero,
      );
    }
}

CustomerAccountDelivery _removedDelivery() => CustomerAccountDelivery(
  id: 'removed',
  deliveryDate: DateTime(2026, 12, 4),
  itemId: 'item-brick',
  itemName: 'Brick',
  loads: 1,
  quantity: Decimal.fromInt(1000),
  unit: 'brick',
  rate: Decimal.fromInt(20),
  total: Decimal.fromInt(20000),
);

final _customer = CustomerBalance(
  id: 'customer-1',
  name: 'Ali Traders',
  balance: Decimal.parse('60000.00'),
);

class _TestCustomerListNotifier extends CustomerListNotifier {
  @override
  Future<CustomerListSnapshot> build() async => CustomerListSnapshot(
    customers: [_customer],
    updatedAt: DateTime(2026, 12, 9),
    isCached: false,
  );

  @override
  Future<bool> refresh() async => true;
}

class _FakeCustomerAccountRepository extends CustomerAccountRepository {
  _FakeCustomerAccountRepository(this.account) : super(_createClient());

  final CustomerAccount account;
  String? requestedCustomerId;
  DateTime? requestedStartDate;
  DateTime? requestedEndDate;

  @override
  Future<CustomerAccount> fetchAccount(
    String customerId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    requestedCustomerId = customerId;
    requestedStartDate = startDate;
    requestedEndDate = endDate;
    return account;
  }
}

class _FakeDeliveryRepository extends DeliveryRepository {
  _FakeDeliveryRepository() : super(_createClient());

  String? deletedId;
  String? restoredId;

  @override
  Future<void> softDeleteDelivery(String id) async {
    deletedId = id;
  }

  @override
  Future<void> restoreDelivery(String id) async {
    restoredId = id;
  }
}

SupabaseClient _createClient() {
  final client = SupabaseClient(
    'https://example.supabase.co',
    'public-test-key',
  );
  client.auth.stopAutoRefresh();
  return client;
}
