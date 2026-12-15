import 'dart:typed_data';

import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/money.dart';
import '../../customers/data/customer_account.dart';

class CustomerBillDetails {
  const CustomerBillDetails({
    required this.shopName,
    required this.firstContactName,
    required this.firstContactPhone,
    required this.secondContactName,
    required this.secondContactPhone,
  });

  const CustomerBillDetails.fromEnvironment()
    : shopName = const String.fromEnvironment('BILL_SHOP_NAME'),
      firstContactName = const String.fromEnvironment('BILL_CONTACT_ONE_NAME'),
      firstContactPhone = const String.fromEnvironment(
        'BILL_CONTACT_ONE_PHONE',
      ),
      secondContactName = const String.fromEnvironment('BILL_CONTACT_TWO_NAME'),
      secondContactPhone = const String.fromEnvironment(
        'BILL_CONTACT_TWO_PHONE',
      );

  final String shopName;
  final String firstContactName;
  final String firstContactPhone;
  final String secondContactName;
  final String secondContactPhone;

  bool get isComplete =>
      shopName.trim().isNotEmpty &&
      firstContactName.trim().isNotEmpty &&
      firstContactPhone.trim().isNotEmpty &&
      secondContactName.trim().isNotEmpty &&
      secondContactPhone.trim().isNotEmpty;
}

const customerBillDetails = CustomerBillDetails.fromEnvironment();

Future<Uint8List> buildCustomerBillPdf({
  required CustomerAccount account,
  required CustomerAccountDateRange? dateRange,
  required CustomerBillDetails details,
  required PdfPageFormat pageFormat,
}) async {
  if (!details.isComplete) {
    throw ArgumentError('Complete bill shop and contact details are required.');
  }
  if (dateRange != null && dateRange.customerId != account.customerId) {
    throw ArgumentError('Bill date range belongs to another customer.');
  }

  final document = pw.Document();
  document.addPage(
    pw.MultiPage(
      pageFormat: pageFormat,
      margin: const pw.EdgeInsets.all(28),
      footer: (context) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          'Page ${context.pageNumber} of ${context.pagesCount}',
          style: const pw.TextStyle(fontSize: 8),
        ),
      ),
      build: (context) => [
        pw.Center(
          child: pw.Text(
            details.shopName,
            style: pw.TextStyle(fontSize: 19, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Center(
          child: pw.Text(
            '${details.firstContactName}: ${details.firstContactPhone}',
            style: const pw.TextStyle(fontSize: 9),
          ),
        ),
        pw.Center(
          child: pw.Text(
            '${details.secondContactName}: ${details.secondContactPhone}',
            style: const pw.TextStyle(fontSize: 9),
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Divider(),
        pw.Text(
          'Customer bill',
          style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 6),
        pw.Text('Customer: ${account.name}'),
        pw.Text('Period: ${_formatPeriod(dateRange)}'),
        pw.SizedBox(height: 12),
        if (account.deliveries.isEmpty)
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 12),
            child: pw.Text('No deliveries in this period.'),
          )
        else
          pw.TableHelper.fromTextArray(
            headers: const [
              'Date',
              'Item / details',
              'Loads',
              'Quantity',
              'Rate',
              'Amount',
            ],
            data: account.deliveries
                .map(
                  (delivery) => [
                    DateFormat('dd/MM/yyyy').format(delivery.deliveryDate),
                    _deliveryDescription(delivery),
                    delivery.loads.toString(),
                    '${delivery.quantity} ${delivery.unit}',
                    formatMoney(delivery.rate),
                    formatMoney(delivery.total),
                  ],
                )
                .toList(growable: false),
            headerStyle: pw.TextStyle(
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
            ),
            cellStyle: const pw.TextStyle(fontSize: 7),
            cellPadding: const pw.EdgeInsets.all(4),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            border: pw.TableBorder.all(color: PdfColors.grey500, width: 0.4),
            columnWidths: const {
              0: pw.FixedColumnWidth(55),
              1: pw.FlexColumnWidth(1),
              2: pw.FixedColumnWidth(37),
              3: pw.FixedColumnWidth(72),
              4: pw.FixedColumnWidth(73),
              5: pw.FixedColumnWidth(80),
            },
            cellAlignments: const {
              2: pw.Alignment.centerRight,
              3: pw.Alignment.centerRight,
              4: pw.Alignment.centerRight,
              5: pw.Alignment.centerRight,
            },
          ),
        pw.SizedBox(height: 16),
        _totalRow('Total billed', account.totalBilled),
        _totalRow('Total paid', account.totalPaid),
        pw.Divider(),
        _totalRow('Balance', account.balance, emphasized: true),
      ],
    ),
  );
  return document.save();
}

String customerBillFileName(String customerName) {
  final safeName = customerName
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return 'sadaqat-material-supplier-${safeName.isEmpty ? 'customer' : safeName}-bill.pdf';
}

String _formatPeriod(CustomerAccountDateRange? dateRange) {
  if (dateRange == null) return 'All dates';
  final formatter = DateFormat('dd/MM/yyyy');
  return '${formatter.format(dateRange.startDate)} - '
      '${formatter.format(dateRange.endDate)}';
}

String _deliveryDescription(CustomerAccountDelivery delivery) {
  final details = <String>[
    delivery.itemName,
    if (delivery.mark != null) 'Mark ${delivery.mark}',
    if (delivery.variant != null) delivery.variant!,
  ];
  return details.join(' - ');
}

pw.Widget _totalRow(String label, Decimal amount, {bool emphasized = false}) {
  final style = pw.TextStyle(
    fontSize: emphasized ? 12 : 10,
    fontWeight: emphasized ? pw.FontWeight.bold : pw.FontWeight.normal,
  );
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 3),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: style),
        pw.Text(formatMoney(amount), style: style),
      ],
    ),
  );
}
