// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/business_dates.dart';
import '../data/delivery_report_summary.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime _start = clampToBusinessDate(
    DateTime.now().subtract(const Duration(days: 30)),
  );
  DateTime _end = businessToday;
  DeliveryReportSummary? _report;
  bool _loading = false;

  String _date(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final response = await Supabase.instance.client
          .rpc(
            'delivery_report_for_date_range',
            params: {'p_start_date': _date(_start), 'p_end_date': _date(_end)},
          )
          .single();
      setState(() {
        _report = DeliveryReportSummary.fromJson(
          Map<String, dynamic>.from(response as Map),
        );
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _shareCsv() async {
    final deliveries = await Supabase.instance.client
        .from('deliveries')
        .select('delivery_date,loads,quantity,unit,rate,total')
        .isFilter('deleted_at', null)
        .gte('delivery_date', _date(_start))
        .lte('delivery_date', _date(_end));
    final buffer = StringBuffer()
      ..writeln('date,loads,quantity,unit,rate,total');
    for (final row in deliveries) {
      buffer.writeln(
        '${row['delivery_date']},${row['loads']},${row['quantity']},${row['unit']},${row['rate']},${row['total']}',
      );
    }
    await SharePlus.instance.share(
      ShareParams(text: buffer.toString(), subject: 'Delivery CSV'),
    );
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final report = _report;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text('Reports'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final value = await showDatePicker(
                            context: context,
                            initialDate: _start,
                            firstDate: earliestBusinessDate,
                            lastDate: _end,
                          );
                          if (value != null) setState(() => _start = value);
                        },
                        child: Text(DateFormat('dd/MM/yyyy').format(_start)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final value = await showDatePicker(
                            context: context,
                            initialDate: _end,
                            firstDate: _start,
                            lastDate: businessToday,
                          );
                          if (value != null) setState(() => _end = value);
                        },
                        child: Text(DateFormat('dd/MM/yyyy').format(_end)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _load,
                  child: const Text('Load Report'),
                ),
                const SizedBox(height: 16),
                if (report == null)
                  const Text('Report could not be loaded.')
                else
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rs. ${report.totalBilled}',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('Deliveries: ${report.deliveryCount}'),
                        Text('Loads: ${report.totalLoads}'),
                        Text('Payments: ${report.paymentCount}'),
                        Text('Paid: Rs. ${report.totalPaid}'),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: _shareCsv,
                    icon: const Icon(Icons.share_outlined),
                    label: const Text('Share CSV'),
                  ),
                ),
              ],
            ),
    );
  }
}
