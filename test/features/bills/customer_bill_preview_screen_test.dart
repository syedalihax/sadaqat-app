import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sadaqat_app/features/bills/data/customer_bill_pdf.dart';
import 'package:sadaqat_app/features/bills/ui/customer_bill_preview_screen.dart';
import 'package:sadaqat_app/features/customers/data/customer_account.dart';

void main() {
  testWidgets('shares the generated bill PDF with its filename and MIME type', (
    tester,
  ) async {
    ShareParams? sharedParams;
    await tester.pumpWidget(
      MaterialApp(
        home: CustomerBillPreviewScreen(
          arguments: _arguments,
          details: _details,
          onShare: (params) async {
            sharedParams = params;
          },
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('shareCustomerBillButton')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(sharedParams, isNotNull);
    expect(sharedParams!.title, 'Share bill PDF');
    expect(sharedParams!.fileNameOverrides, [
      customerBillFileName(_arguments.account.name),
    ]);
    final file = sharedParams!.files!.single;
    expect(file.mimeType, 'application/pdf');
    expect(utf8.decode((await file.readAsBytes()).take(4).toList()), '%PDF');
  });

  testWidgets('shows a message when the share sheet cannot open', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CustomerBillPreviewScreen(
          arguments: _arguments,
          details: _details,
          onShare: (params) async {
            throw PlatformException(code: 'share_failed');
          },
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('shareCustomerBillButton')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      find.text('Could not share bill. Please try again.'),
      findsOneWidget,
    );
  });
}

final _arguments = CustomerBillPreviewArguments(
  account: CustomerAccount(
    customerId: 'customer-1',
    name: 'Ali Traders',
    totalBilled: Decimal.fromInt(160000),
    totalPaid: Decimal.fromInt(100000),
    balance: Decimal.fromInt(60000),
    deliveries: const [],
  ),
  dateRange: CustomerAccountDateRange(
    customerId: 'customer-1',
    startDate: DateTime(2026, 12, 3),
    endDate: DateTime(2026, 12, 6),
  ),
);

const _details = CustomerBillDetails(
  shopName: 'Test Material Supplier',
  firstContactName: 'Test Contact One',
  firstContactPhone: '03000000000',
  secondContactName: 'Test Contact Two',
  secondContactPhone: '03000000001',
);
