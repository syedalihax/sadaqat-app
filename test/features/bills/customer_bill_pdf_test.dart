import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:sadaqat_app/features/bills/data/customer_bill_pdf.dart';
import 'package:sadaqat_app/features/customers/data/customer_account.dart';

void main() {
  test(
    'builds a PDF from database delivery and totals for the chosen dates',
    () async {
      final bytes = await buildCustomerBillPdf(
        account: _account(),
        dateRange: CustomerAccountDateRange(
          customerId: 'customer-1',
          startDate: DateTime(2026, 12, 3),
          endDate: DateTime(2026, 12, 6),
        ),
        details: _details,
        pageFormat: PdfPageFormat.a4,
      );

      expect(utf8.decode(bytes.sublist(0, 4)), '%PDF');
      expect(bytes.length, greaterThan(1000));
      expect(
        customerBillFileName('Ali Traders'),
        'sadaqat-material-supplier-ali-traders-bill.pdf',
      );
    },
  );

  test('builds a bill with no deliveries and a payment-only balance', () async {
    final bytes = await buildCustomerBillPdf(
      account: _account(
        totalBilled: Decimal.zero,
        totalPaid: Decimal.parse('1.50'),
        balance: Decimal.parse('-1.50'),
        deliveries: const [],
      ),
      dateRange: CustomerAccountDateRange(
        customerId: 'customer-1',
        startDate: DateTime(2026, 12, 7),
        endDate: DateTime(2026, 12, 7),
      ),
      details: _details,
      pageFormat: PdfPageFormat.a4,
    );

    expect(utf8.decode(bytes.sublist(0, 4)), '%PDF');
  });

  test('builds a bill with a very large database total', () async {
    final amount = Decimal.parse('999999999999.00');
    final bytes = await buildCustomerBillPdf(
      account: _account(
        totalBilled: amount,
        totalPaid: Decimal.zero,
        balance: amount,
        deliveries: [
          CustomerAccountDelivery(
            id: 'large-delivery',
            deliveryDate: DateTime(2026, 12, 7),
            itemId: 'item-1',
            itemName: 'Material',
            loads: 100,
            quantity: Decimal.one,
            unit: 'load',
            rate: Decimal.parse('9999999999.99'),
            total: amount,
          ),
        ],
      ),
      dateRange: null,
      details: _details,
      pageFormat: PdfPageFormat.a4,
    );

    expect(utf8.decode(bytes.sublist(0, 4)), '%PDF');
  });

  test('rejects missing shop contact details', () async {
    await expectLater(
      buildCustomerBillPdf(
        account: _account(),
        dateRange: null,
        details: const CustomerBillDetails(
          shopName: '',
          firstContactName: '',
          firstContactPhone: '',
          secondContactName: '',
          secondContactPhone: '',
        ),
        pageFormat: PdfPageFormat.a4,
      ),
      throwsArgumentError,
    );
  });
}

CustomerAccount _account({
  Decimal? totalBilled,
  Decimal? totalPaid,
  Decimal? balance,
  List<CustomerAccountDelivery>? deliveries,
}) => CustomerAccount(
  customerId: 'customer-1',
  name: 'Ali Traders',
  totalBilled: totalBilled ?? Decimal.parse('160000'),
  totalPaid: totalPaid ?? Decimal.parse('100000'),
  balance: balance ?? Decimal.parse('60000'),
  deliveries:
      deliveries ??
      [
        CustomerAccountDelivery(
          id: 'delivery-1',
          deliveryDate: DateTime(2026, 12, 6),
          itemId: 'item-1',
          itemName: 'Brick',
          loads: 2,
          quantity: Decimal.fromInt(4000),
          unit: 'brick',
          rate: Decimal.fromInt(20),
          total: Decimal.fromInt(160000),
        ),
      ],
);

const _details = CustomerBillDetails(
  shopName: 'Test Material Supplier',
  firstContactName: 'Test Contact One',
  firstContactPhone: '03000000000',
  secondContactName: 'Test Contact Two',
  secondContactPhone: '03000000001',
);
