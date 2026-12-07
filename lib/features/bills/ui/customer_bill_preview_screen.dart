import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../customers/data/customer_account.dart';
import '../data/customer_bill_pdf.dart';

class CustomerBillPreviewArguments {
  const CustomerBillPreviewArguments({
    required this.account,
    required this.dateRange,
  });

  final CustomerAccount account;
  final CustomerAccountDateRange? dateRange;
}

class CustomerBillPreviewScreen extends StatelessWidget {
  const CustomerBillPreviewScreen({
    super.key,
    required this.arguments,
    this.details = customerBillDetails,
    this.onShare,
  });

  final CustomerBillPreviewArguments arguments;
  final CustomerBillDetails details;
  final Future<void> Function(ShareParams params)? onShare;

  @override
  Widget build(BuildContext context) {
    if (!details.isComplete) {
      return Scaffold(
        appBar: AppBar(title: const Text('Bill PDF')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Bill shop details are not configured. Please contact the app administrator.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bill PDF'),
        actions: [
          IconButton(
            key: const Key('shareCustomerBillButton'),
            tooltip: 'Share bill PDF',
            onPressed: () => _shareBill(context),
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: PdfPreview(
        key: const Key('customerBillPdfPreview'),
        build: (pageFormat) => buildCustomerBillPdf(
          account: arguments.account,
          dateRange: arguments.dateRange,
          details: details,
          pageFormat: pageFormat,
        ),
        pdfFileName: customerBillFileName(arguments.account.name),
        initialPageFormat: PdfPageFormat.a4,
        pageFormats: const {'A4': PdfPageFormat.a4},
        allowSharing: false,
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
        onError: (context, error) => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Could not create the bill PDF. Please try again.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
        onPrintError: (context, error) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open print or save. Please try again.'),
            ),
          );
        },
      ),
    );
  }

  Future<void> _shareBill(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final params = ShareParams(
        title: 'Share bill PDF',
        files: [
          XFile.fromData(
            await buildCustomerBillPdf(
              account: arguments.account,
              dateRange: arguments.dateRange,
              details: details,
              pageFormat: PdfPageFormat.a4,
            ),
            mimeType: 'application/pdf',
          ),
        ],
        fileNameOverrides: [customerBillFileName(arguments.account.name)],
      );

      final share = onShare;
      if (share == null) {
        await SharePlus.instance.share(params);
      } else {
        await share(params);
      }
    } on PlatformException {
      _showShareError(messenger);
    } on FormatException {
      _showShareError(messenger);
    } on FileSystemException {
      _showShareError(messenger);
    }
  }

  void _showShareError(ScaffoldMessengerState messenger) {
    if (!messenger.mounted) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('Could not share bill. Please try again.')),
    );
  }
}
