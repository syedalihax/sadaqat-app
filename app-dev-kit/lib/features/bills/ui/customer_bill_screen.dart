// ignore: deprecated_member_use
import 'dart:typed_data';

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

class CustomerBillScreen extends StatefulWidget {
  const CustomerBillScreen({super.key, required this.customerId});

  final String customerId;

  @override
  State<CustomerBillScreen> createState() => _CustomerBillScreenState();
}

class _CustomerBillScreenState extends State<CustomerBillScreen> {
  DateTime _from = clampToBusinessDate(
    DateTime.now().subtract(const Duration(days: 30)),
  );
  DateTime _to = businessToday;
  bool _isSharing = false;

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
              for (final row in deliveries)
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text('Customer Bill'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _from,
                        firstDate: earliestBusinessDate,
                        lastDate: _to,
                      );
                      if (date != null) setState(() => _from = date);
                    },
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text('From: ${_date(_from)}'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _to,
                        firstDate: _from,
                        lastDate: businessToday,
                      );
                      if (date != null) setState(() => _to = date);
                    },
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text('To: ${_date(_to)}'),
                  ),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _isSharing ? null : _shareBill,
                icon: _isSharing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.share_outlined),
                label: Text(
                  _isSharing ? 'Preparing bill...' : 'Share Bill PDF',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
