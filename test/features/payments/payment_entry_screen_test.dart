import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sadaqat_app/features/customers/data/customer_balance.dart';
import 'package:sadaqat_app/features/customers/data/customer_account.dart';
import 'package:sadaqat_app/features/customers/providers/customer_account_providers.dart';
import 'package:sadaqat_app/features/payments/data/customer_payment.dart';
import 'package:sadaqat_app/features/payments/data/payment_allocation.dart';
import 'package:sadaqat_app/features/payments/data/payment_repository.dart';
import 'package:sadaqat_app/features/payments/providers/payment_providers.dart';
import 'package:sadaqat_app/features/payments/ui/payment_entry_screen.dart';
import 'package:sadaqat_app/features/offline_queue/providers/pending_entry_providers.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../offline_queue/fake_pending_entry_storage.dart';

void main() {
  test(
    'repository rejects invalid precision and empty payment methods',
    () async {
      final client = _createClient();
      addTearDown(client.auth.stopAutoRefresh);
      final repository = PaymentRepository(client);
      final date = DateTime(2026, 12, 7);

      await expectLater(
        repository.savePayment(
          customerId: _customer.id,
          paymentDate: date,
          amount: Decimal.parse('0.001'),
          method: 'Cash',
        ),
        throwsArgumentError,
      );
      await expectLater(
        repository.savePayment(
          customerId: _customer.id,
          paymentDate: date,
          amount: Decimal.one,
          method: ' ',
        ),
        throwsArgumentError,
      );
    },
  );

  test('parses a payment row with exact decimal amount', () {
    final payment = CustomerPayment.fromMap({
      'id': 'payment-1',
      'payment_date': '2026-12-07',
      'amount': '1234.50',
      'method': 'Cash',
      'notes': null,
    });

    expect(payment.amount, Decimal.parse('1234.50'));
    expect(payment.paymentDate, DateTime(2026, 12, 7));
    expect(payment.method, 'Cash');
    expect(payment.unallocatedAmount, Decimal.parse('1234.50'));
  });

  test('parses allocation reversal history without losing decimal precision', () {
    final payment = CustomerPayment.fromMap({
      'id': 'payment-1',
      'payment_date': '2026-12-07',
      'amount': '1250.50',
      'method': 'Cash',
      'notes': null,
      'allocations': [
        {
          'id': 'allocation-old',
          'delivery_id': 'delivery-old',
          'amount': '1000.25',
          'is_reversed': true,
          'reversal_reason': 'Wrong delivery',
          'replacement_delivery_id': 'delivery-new',
        },
        {
          'id': 'allocation-new',
          'delivery_id': 'delivery-new',
          'amount': '1000.25',
          'is_reversed': false,
          'reversal_reason': null,
          'replacement_delivery_id': null,
        },
      ],
    });

    expect(payment.allocatedAmount, Decimal.parse('1000.25'));
    expect(payment.unallocatedAmount, Decimal.parse('250.25'));
    expect(payment.allocations.first.isReversed, isTrue);
    expect(payment.allocations.first.reversalReason, 'Wrong delivery');
  });

  test('rejects inconsistent payment allocation totals', () {
    expect(
      () => PaymentAllocationResult.fromMap({
        'payment_id': 'payment-1',
        'amount': '100.00',
        'allocated_amount': '80.00',
        'unallocated_amount': '10.00',
      }),
      throwsFormatException,
    );
  });

  testWidgets('validates amount and saves a payment with its details', (
    WidgetTester tester,
  ) async {
    final repository = _FakePaymentRepository();
    final expectedDate = DateTime.now();
    bool? saved;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [paymentRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  saved = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => PaymentEntryScreen(customer: _customer),
                    ),
                  );
                },
                child: const Text('Open payment form'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open payment form'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('paymentAmountField')), '0');
    await tester.tap(find.byKey(const Key('savePaymentButton')));
    await tester.pumpAndSettle();
    expect(
      find.text('Amount must be greater than zero and within the limit.'),
      findsOneWidget,
    );
    expect(repository.savedAmount, isNull);

    await tester.enterText(
      find.byKey(const Key('paymentAmountField')),
      '0.001',
    );
    await tester.tap(find.byKey(const Key('savePaymentButton')));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a valid amount with up to 2 decimal places.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('paymentAmountField')),
      '1000000000000',
    );
    await tester.tap(find.byKey(const Key('savePaymentButton')));
    await tester.pumpAndSettle();
    expect(
      find.text('Amount must be greater than zero and within the limit.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const Key('paymentAmountField')),
      '1234.50',
    );
    await tester.enterText(
      find.byKey(const Key('paymentMethodField')),
      'Bank transfer',
    );
    await tester.enterText(find.byKey(const Key('paymentNotesField')), 'Ref 9');
    await tester.tap(find.byKey(const Key('savePaymentButton')));
    await tester.pumpAndSettle();

    expect(saved, isTrue);
    expect(repository.savedCustomerId, _customer.id);
    expect(repository.savedAmount, Decimal.parse('1234.50'));
    expect(repository.savedMethod, 'Bank transfer');
    expect(repository.savedNotes, 'Ref 9');
    expect(repository.savedDate?.year, expectedDate.year);
    expect(repository.savedDate?.month, expectedDate.month);
    expect(repository.savedDate?.day, expectedDate.day);
  });

  testWidgets('keeps entered payment details after an offline failure', (
    WidgetTester tester,
  ) async {
    final storage = FakePendingEntryStorage();
    final repository = _FakePaymentRepository()..failOffline = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          paymentRepositoryProvider.overrideWithValue(repository),
          pendingEntryStorageProvider.overrideWithValue(storage),
          pendingEntryUserIdProvider.overrideWithValue('user-1'),
        ],
        child: MaterialApp(home: PaymentEntryScreen(customer: _customer)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('paymentAmountField')), '2500');
    await tester.tap(find.byKey(const Key('savePaymentButton')));
    await tester.pumpAndSettle();

    expect(find.text('Payment saved on this phone'), findsOneWidget);
    expect(storage.entries, hasLength(1));
    expect(storage.entries.single.type.name, 'payment');
    expect(storage.entries.single.payload['id'], repository.savedId);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('paymentAmountField')))
          .controller!
          .text,
      '2500',
    );
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
  });

  testWidgets('manually allocates a payment and reports the remainder', (
    WidgetTester tester,
  ) async {
    final repository = _FakePaymentRepository()
      ..responseUnallocatedAmount = Decimal.parse('50.00');
    bool? saved;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          paymentRepositoryProvider.overrideWithValue(repository),
          customerAccountProvider(_customer.id).overrideWith(
            (ref) async => _allocationAccount(),
          ),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  saved = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => PaymentEntryScreen(customer: _customer),
                    ),
                  );
                },
                child: const Text('Open payment form'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open payment form'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('manualPaymentAllocationSwitch')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('paymentAmountField')), '600');
    await tester.enterText(
      find.byKey(const Key('paymentAllocation-delivery-1')),
      '400',
    );
    await tester.enterText(
      find.byKey(const Key('paymentAllocation-delivery-2')),
      '150',
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('savePaymentButton')),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('savePaymentButton')));
    await tester.pumpAndSettle();

    expect(find.text('Rs. 50 remains unallocated.'), findsOneWidget);
    expect(repository.savedAllocations, hasLength(2));
    expect(repository.savedAllocations![0].amount, Decimal.fromInt(400));
    expect(repository.savedAllocations![1].amount, Decimal.fromInt(150));
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(saved, isTrue);
  });

  testWidgets('shows an error and keeps the form if offline storage fails', (
    WidgetTester tester,
  ) async {
    final storage = FakePendingEntryStorage()..failToAdd = true;
    final repository = _FakePaymentRepository()..failOffline = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          paymentRepositoryProvider.overrideWithValue(repository),
          pendingEntryStorageProvider.overrideWithValue(storage),
          pendingEntryUserIdProvider.overrideWithValue('user-1'),
        ],
        child: MaterialApp(home: PaymentEntryScreen(customer: _customer)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('paymentAmountField')), '2500');
    await tester.tap(find.byKey(const Key('savePaymentButton')));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not save an offline copy. Your details are still here.'),
      findsOneWidget,
    );
    expect(storage.entries, isEmpty);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('paymentAmountField')))
          .controller!
          .text,
      '2500',
    );
  });
}

final _customer = CustomerBalance(
  id: 'customer-1',
  name: 'Ali Traders',
  balance: Decimal.fromInt(5000),
);

class _FakePaymentRepository extends PaymentRepository {
  _FakePaymentRepository() : super(_createClient());

  String? savedCustomerId;
  DateTime? savedDate;
  Decimal? savedAmount;
  String? savedMethod;
  String? savedNotes;
  bool failOffline = false;
  String? savedId;
  List<PaymentAllocationRequest>? savedAllocations;
  Decimal? responseUnallocatedAmount;

  @override
  Future<PaymentAllocationResult> savePayment({
    String? id,
    required String customerId,
    required DateTime paymentDate,
    required Decimal amount,
    required String method,
    String? notes,
    List<PaymentAllocationRequest>? allocations,
  }) async {
    savedId = id;
    if (failOffline) throw const SocketException('offline');
    savedCustomerId = customerId;
    savedDate = paymentDate;
    savedAmount = amount;
    savedMethod = method;
    savedNotes = notes;
    savedAllocations = allocations;
    final unallocatedAmount = responseUnallocatedAmount ?? Decimal.zero;
    return PaymentAllocationResult(
      paymentId: id ?? 'payment-id',
      amount: amount,
      allocatedAmount: amount - unallocatedAmount,
      unallocatedAmount: unallocatedAmount,
    );
  }
}

CustomerAccount _allocationAccount() => CustomerAccount(
  customerId: _customer.id,
  name: _customer.name,
  totalBilled: Decimal.fromInt(1500),
  totalPaid: Decimal.zero,
  balance: Decimal.fromInt(1500),
  deliveries: [
    CustomerAccountDelivery(
      id: 'delivery-1',
      deliveryDate: DateTime(2026, 12, 6),
      itemId: 'item-1',
      itemName: 'Brick',
      loads: 1,
      quantity: Decimal.fromInt(1),
      unit: 'load',
      rate: Decimal.fromInt(1000),
      total: Decimal.fromInt(1000),
      outstandingAmount: Decimal.fromInt(500),
    ),
    CustomerAccountDelivery(
      id: 'delivery-2',
      deliveryDate: DateTime(2026, 12, 5),
      itemId: 'item-2',
      itemName: 'Sand',
      loads: 1,
      quantity: Decimal.fromInt(1),
      unit: 'load',
      rate: Decimal.fromInt(500),
      total: Decimal.fromInt(500),
      outstandingAmount: Decimal.fromInt(200),
    ),
  ],
);

SupabaseClient _createClient() {
  final client = SupabaseClient(
    'https://example.supabase.co',
    'public-test-key',
  );
  client.auth.stopAutoRefresh();
  return client;
}
