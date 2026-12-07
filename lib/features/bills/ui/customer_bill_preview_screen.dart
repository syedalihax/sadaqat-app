import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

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
  const CustomerBillPreviewScreen({super.key, required this.arguments});

  final CustomerBillPreviewArguments arguments;

  @override
  Widget build(BuildContext context) {
    if (!customerBillDetails.isComplete) {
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
      appBar: AppBar(title: const Text('Bill PDF')),
      body: PdfPreview(
        key: const Key('customerBillPdfPreview'),
        build: (pageFormat) => buildCustomerBillPdf(
          account: arguments.account,
          dateRange: arguments.dateRange,
          details: customerBillDetails,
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
}
