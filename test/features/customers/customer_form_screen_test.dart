import 'dart:async';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sadaqat_app/features/customers/data/customer_balance.dart';
import 'package:sadaqat_app/features/customers/data/customer_repository.dart';
import 'package:sadaqat_app/features/customers/providers/customer_providers.dart';
import 'package:sadaqat_app/features/customers/ui/customer_form_screen.dart';

void main() {
  testWidgets('requires a name and trims fields before adding a customer', (
    WidgetTester tester,
  ) async {
    final repository = _FakeCustomerRepository();
    await _openCustomerForm(tester, repository);

    await tester.enterText(find.byKey(const Key('customerNameField')), '   ');
    await tester.tap(find.byKey(const Key('saveCustomerButton')));
    await tester.pump();

    expect(find.text('Enter customer name.'), findsOneWidget);
    expect(repository.savedName, isNull);

    await tester.enterText(
      find.byKey(const Key('customerNameField')),
      '  Ali Traders  ',
    );
    await tester.enterText(find.byKey(const Key('customerPhoneField')), '   ');
    await tester.tap(find.byKey(const Key('saveCustomerButton')));
    await tester.pumpAndSettle();

    expect(repository.savedId, isNull);
    expect(repository.savedName, 'Ali Traders');
    expect(repository.savedPhone, isNull);
  });

  testWidgets('pre-fills and updates the selected customer', (
    WidgetTester tester,
  ) async {
    final repository = _FakeCustomerRepository();
    final customer = CustomerBalance(
      id: 'customer-1',
      name: 'Ali Traders',
      phone: '03001234567',
      balance: Decimal.fromInt(0),
    );
    await _openCustomerForm(tester, repository, customer: customer);

    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('customerNameField')))
          .controller!
          .text,
      'Ali Traders',
    );
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('customerPhoneField')))
          .controller!
          .text,
      '03001234567',
    );

    await tester.enterText(
      find.byKey(const Key('customerNameField')),
      '  Ali Building Store ',
    );
    await tester.enterText(
      find.byKey(const Key('customerPhoneField')),
      '  03009998877 ',
    );
    await tester.tap(find.byKey(const Key('saveCustomerButton')));
    await tester.pumpAndSettle();

    expect(repository.savedId, 'customer-1');
    expect(repository.savedName, 'Ali Building Store');
    expect(repository.savedPhone, '03009998877');
  });

  testWidgets('shows a loading state and a clear message when saving fails', (
    WidgetTester tester,
  ) async {
    final completer = Completer<void>();
    final repository = _FakeCustomerRepository(
      onSave: (id, name, phone) => completer.future,
    );
    await _openCustomerForm(tester, repository);
    await tester.enterText(
      find.byKey(const Key('customerNameField')),
      'Ali Traders',
    );

    await tester.tap(find.byKey(const Key('saveCustomerButton')));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester
          .widget<ElevatedButton>(find.byKey(const Key('saveCustomerButton')))
          .onPressed,
      isNull,
    );

    completer.completeError(const SocketException('offline'));
    await tester.pumpAndSettle();

    expect(
      find.text('No internet connection. Check your internet and try again.'),
      findsOneWidget,
    );
  });
}

Future<void> _openCustomerForm(
  WidgetTester tester,
  CustomerRepository repository, {
  CustomerBalance? customer,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [customerRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () {
                Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (context) =>
                        CustomerFormScreen(customer: customer),
                  ),
                );
              },
              child: const Text('Open customer form'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open customer form'));
  await tester.pumpAndSettle();
}

class _FakeCustomerRepository implements CustomerRepository {
  _FakeCustomerRepository({this.onSave});

  final Future<void> Function(String? id, String name, String? phone)? onSave;
  String? savedId;
  String? savedName;
  String? savedPhone;

  @override
  Future<List<CustomerBalance>> fetchActiveCustomers() async => [];

  @override
  Future<void> saveCustomer({
    String? id,
    required String name,
    String? phone,
  }) async {
    savedId = id;
    savedName = name;
    savedPhone = phone;
    await onSave?.call(id, name, phone);
  }
}
