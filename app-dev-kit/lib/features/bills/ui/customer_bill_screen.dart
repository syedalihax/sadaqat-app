// ignore: deprecated_member_use
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:decimal/decimal.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/business_dates.dart';
import '../../../../core/widgets/stitch_header.dart';

class CustomerBillScreen extends StatefulWidget {
  const CustomerBillScreen({super.key, required this.customerId});

  final String customerId;

  @override
  State<CustomerBillScreen> createState() => _CustomerBillScreenState();
}

class _CustomerBillScreenState extends State<CustomerBillScreen> {
  static const int _billRecordLimit = 15;

  DateTime _from = clampToBusinessDate(
    DateTime.now().subtract(const Duration(days: 30)),
  );
  DateTime _to = businessToday;
  bool _isSharing = false;
  bool _includeOldBalance = false;

  Future<void> _shareBill() async {
    setState(() => _isSharing = true);
    try {
      final bytes = await _buildPdf();
      await Printing.sharePdf(bytes: bytes, filename: 'customer-bill.pdf');

      final customerRow = await Supabase.instance.client
          .from('customers')
          .select('name')
          .eq('id', widget.customerId)
          .maybeSingle();
      if (!mounted) return;
      final name = customerRow?['name']?.toString() ?? 'Customer';
      final period = '${_date(_from)} تا ${_date(_to)}';
      final encodedName = Uri.encodeQueryComponent(name);
      final encodedPeriod = Uri.encodeQueryComponent(period);
      context.go(
        '/bills/complete/${widget.customerId}'
        '?name=$encodedName&period=$encodedPeriod',
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bill share nahi ho saka: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  String _date(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

  Future<List<Map<String, dynamic>>> _deliveries() async {
    final rows = await Supabase.instance.client
        .from('deliveries')
        .select('delivery_date,loads,quantity,unit,rate,total,items(name)')
        .eq('customer_id', widget.customerId)
        .gte('delivery_date', _date(_from))
        .lte('delivery_date', _date(_to))
        .isFilter('deleted_at', null)
        .order('delivery_date');
    return [for (final row in rows) Map<String, dynamic>.from(row as Map)];
  }

  Future<List<Map<String, dynamic>>> _payments() async {
    final rows = await Supabase.instance.client
        .from('payments')
        .select('payment_date,amount,method,notes')
        .eq('customer_id', widget.customerId)
        .gte('payment_date', _date(_from))
        .lte('payment_date', _date(_to))
        .isFilter('deleted_at', null)
        .order('payment_date');
    return [for (final row in rows) Map<String, dynamic>.from(row as Map)];
  }

  Future<Uint8List> _buildPdf() async {
    final customerRow = await Supabase.instance.client
        .from('customers')
        .select('name,phone,address')
        .eq('id', widget.customerId)
        .maybeSingle();
    final deliveries = await _deliveries();
    final payments = await _payments();
    final billDeliveries = deliveries.take(_billRecordLimit).toList();
    final hasContinuation = deliveries.length > _billRecordLimit;
    final pdf = pw.Document();
    final dateFormat = DateFormat('dd/MM/yyyy');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Text(
            'Sadaqat App',
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Customer Bill',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.Text('Customer: ${customerRow?['name'] ?? ''}'),
          pw.Text('Phone: ${customerRow?['phone'] ?? ''}'),
          pw.Text(
            'Period: ${dateFormat.format(_from)} - ${dateFormat.format(_to)}',
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Deliveries',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: const ['Date', 'Item', 'Loads', 'Unit', 'Rate', 'Total'],
            data: [
              for (final row in billDeliveries)
                [
                  row['delivery_date']?.toString() ?? '',
                  _relationName(row['items']),
                  row['loads']?.toString() ?? '',
                  row['unit']?.toString() ?? '',
                  row['rate']?.toString() ?? '',
                  row['total']?.toString() ?? '',
                ],
            ],
          ),
          if (hasContinuation)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 8),
              child: pw.Text(
                'Continuation: ${deliveries.length - _billRecordLimit} additional record(s) exceed this bill\'s 15-row limit.',
                style: pw.TextStyle(
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.red700,
                ),
              ),
            ),
          pw.SizedBox(height: 12),
          pw.Text(
            'Payments',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: const ['Date', 'Method', 'Amount'],
            data: [
              for (final row in payments)
                [
                  row['payment_date']?.toString() ?? '',
                  row['method']?.toString() ?? '',
                  row['amount']?.toString() ?? '',
                ],
            ],
          ),
        ],
      ),
    );
    return pdf.save();
  }

  String _relationName(dynamic relation) {
    if (relation is Map) return relation['name']?.toString() ?? '';
    if (relation is List && relation.isNotEmpty && relation.first is Map) {
      return (relation.first as Map)['name']?.toString() ?? '';
    }
    return '';
  }

  Future<Map<String, dynamic>> _previewData() async {
    final customerRow = await Supabase.instance.client
        .from('customers')
        .select('name,phone,address')
        .eq('id', widget.customerId)
        .maybeSingle();
    final deliveries = await _deliveries();
    final payments = await _payments();
    return {
      'customer': Map<String, dynamic>.from(customerRow ?? const {}),
      'deliveries': deliveries,
      'payments': payments,
    };
  }

  void _setPeriod(DateTime from, DateTime to) {
    setState(() {
      _from = clampToBusinessDate(from);
      _to = clampToBusinessDate(to);
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Directionality(
      textDirection: ui.TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              StitchHeader(
                title: 'Digital Bill',
                urduTitle: 'ڈیجیٹل بل',
                onBack: () => context.go('/customers/${widget.customerId}'),
              ),
              Expanded(
                child: FutureBuilder<Map<String, dynamic>>(
                  future: _previewData(),
                  builder: (context, snapshot) {
                    final customer =
                        snapshot.data?['customer'] as Map<String, dynamic>?;
                    final deliveries =
                        (snapshot.data?['deliveries'] as List<dynamic>?)
                            ?.cast<Map<String, dynamic>>() ??
                        const <Map<String, dynamic>>[];
                    final payments =
                        (snapshot.data?['payments'] as List<dynamic>?)
                            ?.cast<Map<String, dynamic>>() ??
                        const <Map<String, dynamic>>[];
                    final billDeliveries = deliveries
                        .take(_billRecordLimit)
                        .toList();

                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x1A1F2329),
                                blurRadius: 16,
                                offset: Offset(0, 8),
                                spreadRadius: -8,
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SwitchListTile.adaptive(
                                contentPadding: EdgeInsets.zero,
                                value: _includeOldBalance,
                                onChanged: (value) =>
                                    setState(() => _includeOldBalance = value),
                                title: const Text(
                                  'پرانا حساب',
                                  textDirection: ui.TextDirection.rtl,
                                  style: TextStyle(
                                    color: AppColors.ink,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${dateFormat.format(_from)} - ${dateFormat.format(_to)}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.ink,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  OutlinedButton(
                                    onPressed: () {
                                      final to = businessToday;
                                      _setPeriod(
                                        clampToBusinessDate(
                                          to.subtract(const Duration(days: 30)),
                                        ),
                                        to,
                                      );
                                    },
                                    child: const Text('پچھلے 30 دن'),
                                  ),
                                  OutlinedButton(
                                    onPressed: () {
                                      final now = businessToday;
                                      _setPeriod(
                                        DateTime(now.year, now.month, 1),
                                        now,
                                      );
                                    },
                                    child: const Text('اس مہینہ'),
                                  ),
                                  OutlinedButton(
                                    onPressed: () async {
                                      final date = await showDatePicker(
                                        context: context,
                                        initialDate: _from,
                                        firstDate: earliestBusinessDate,
                                        lastDate: _to,
                                      );
                                      if (date != null) {
                                        setState(
                                          () =>
                                              _from = clampToBusinessDate(date),
                                        );
                                      }
                                    },
                                    child: Text('از: ${_date(_from)}'),
                                  ),
                                  OutlinedButton(
                                    onPressed: () async {
                                      final date = await showDatePicker(
                                        context: context,
                                        initialDate: _to,
                                        firstDate: _from,
                                        lastDate: businessToday,
                                      );
                                      if (date != null) {
                                        setState(
                                          () => _to = clampToBusinessDate(date),
                                        );
                                      }
                                    },
                                    child: Text('تا: ${_date(_to)}'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x1A1F2329),
                                blurRadius: 18,
                                offset: Offset(0, 8),
                                spreadRadius: -8,
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                customer?['name']?.toString() ?? 'Customer',
                                textDirection: ui.TextDirection.rtl,
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  color: AppColors.ink,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'بل نمبر: HB-NNNN',
                                textDirection: ui.TextDirection.rtl,
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  color: AppColors.inkMuted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 14),
                              const Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'تفصیل',
                                      textDirection: ui.TextDirection.rtl,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text('رقم'),
                                ],
                              ),
                              const Divider(height: 20),
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 24),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              else if (snapshot.hasError)
                                const Text('بل کی تفصیل لوڈ نہیں ہو سکی')
                              else
                                for (final row in billDeliveries)
                                  _BillPreviewRow(row: row),
                              if (deliveries.length > _billRecordLimit)
                                const Padding(
                                  padding: EdgeInsets.only(top: 10),
                                  child: Text(
                                    'جاری صفحہ: مزید ریکارڈز اگلی بل پر رہیں گے',
                                    textDirection: ui.TextDirection.rtl,
                                    style: TextStyle(
                                      color: AppColors.terracotta,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              const Divider(height: 24),
                              _BillSummaryRow(
                                label: 'وصول شدہ رقم',
                                value: payments
                                    .fold<Decimal>(
                                      Decimal.zero,
                                      (sum, row) =>
                                          sum +
                                          (Decimal.tryParse(
                                                row['amount']?.toString() ?? '',
                                              ) ??
                                              Decimal.zero),
                                    )
                                    .toString(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 56,
                          child: ElevatedButton.icon(
                            onPressed: _isSharing ? null : _shareBill,
                            icon: _isSharing
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.share_outlined),
                            label: Text(
                              _isSharing
                                  ? 'بل تیار ہو رہا ہے...'
                                  : 'بل شیئر کریں',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.navyDeep,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BillPreviewRow extends StatelessWidget {
  const _BillPreviewRow({required this.row});

  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) {
    final item = _billRelationName(row['items']);
    final date = row['delivery_date']?.toString() ?? '';
    final loads = row['loads']?.toString() ?? '';
    final unit = row['unit']?.toString() ?? '';
    final rate = row['rate']?.toString() ?? '';
    final total = row['total']?.toString() ?? '';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              '$date  $loads $item $unit · ریٹ $rate',
              textDirection: ui.TextDirection.rtl,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'روپے $total',
            textDirection: ui.TextDirection.rtl,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _BillSummaryRow extends StatelessWidget {
  const _BillSummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          textDirection: ui.TextDirection.rtl,
          style: const TextStyle(
            color: AppColors.inkMuted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      Text(
        'روپے $value',
        textDirection: ui.TextDirection.rtl,
        style: const TextStyle(
          color: AppColors.ink,
          fontSize: 13,
          fontWeight: FontWeight.w900,
        ),
      ),
    ],
  );
}

String _billRelationName(dynamic relation) {
  if (relation is Map) return relation['name']?.toString() ?? '';
  if (relation is List && relation.isNotEmpty && relation.first is Map) {
    return (relation.first as Map)['name']?.toString() ?? '';
  }
  return '';
}
