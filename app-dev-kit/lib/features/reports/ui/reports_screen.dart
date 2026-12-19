import 'dart:async';
import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show
        AuthException,
        AuthRetryableFetchException,
        PostgrestException,
        Supabase;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../../../core/utils/business_dates.dart';
import '../../../../core/widgets/app_notification.dart';
import '../../backup/data/csv_backup_file.dart';
import '../data/delivery_report_summary.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late DateTime _start = clampToBusinessDate(
    DateTime(businessToday.year, businessToday.month),
  );
  late DateTime _end = businessToday;
  BusinessReportSummary? _report;
  String? _error;
  bool _loading = true;

  String _date(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await Supabase.instance.client
          .rpc(
            'detailed_business_report_for_date_range',
            params: {'p_start_date': _date(_start), 'p_end_date': _date(_end)},
          )
          .single();
      final report = BusinessReportSummary.fromJson(
        Map<String, dynamic>.from(response as Map),
      );
      if (!mounted) return;
      setState(() {
        _report = report;
        _loading = false;
      });
    } on AuthRetryableFetchException catch (error) {
      _loadError('Connection failed: $error');
    } on SocketException catch (error) {
      _loadError('Connection failed: $error');
    } on TimeoutException catch (error) {
      _loadError('Report request timed out: $error');
    } on AuthException catch (error) {
      _loadError('Authentication error: $error');
    } on PostgrestException catch (error) {
      _loadError('Database report failed: ${error.message}');
    } on FormatException catch (error) {
      _loadError('Report data was invalid: $error');
    }
  }

  void _loadError(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _loading = false;
    });
  }

  Future<void> _chooseRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: earliestBusinessDate,
      lastDate: businessDatePickerLastDate(),
      initialDateRange: DateTimeRange(start: _start, end: _end),
    );
    if (range == null) return;
    setState(() {
      _start = range.start;
      _end = range.end;
    });
    await _load();
  }

  Future<void> _setPreset(String preset) async {
    final today = businessToday;
    setState(() {
      if (preset == 'Today') {
        _start = today;
        _end = today;
      } else if (preset == 'This month') {
        _start = clampToBusinessDate(DateTime(today.year, today.month));
        _end = today;
      } else {
        _start = earliestBusinessDate;
        _end = today;
      }
    });
    await _load();
  }

  Future<void> _shareCsv(BusinessReportSummary report) async {
    final rows = <Map<String, dynamic>>[
      {
        'metric': 'deliveries billed',
        'count': report.deliveryCount,
        'amount': report.totalBilled,
      },
      {'metric': 'loads', 'count': report.totalLoads, 'amount': ''},
      {
        'metric': 'customer payments',
        'count': report.paymentCount,
        'amount': report.totalPaid,
      },
      {
        'metric': 'services recorded',
        'count': report.serviceCount,
        'amount': report.totalServiceAmount,
      },
      {
        'metric': 'purchases',
        'count': report.purchaseCount,
        'amount': report.totalPurchases,
      },
      {
        'metric': 'diesel purchases',
        'count': report.dieselCount,
        'amount': report.totalDiesel,
      },
      {
        'metric': 'expenses',
        'count': report.expenseCount,
        'amount': report.totalExpenses,
      },
      for (final vehicle in report.vehicles)
        {
          'metric': 'vehicle: ${vehicle.name}',
          'count':
              '${vehicle.deliveryCount} deliveries, ${vehicle.totalLoads} loads',
          'amount': vehicle.totalBilled,
        },
      for (final vehicle in report.vehicles)
        if (vehicle.serviceCount > 0)
          {
            'metric': 'vehicle services: ${vehicle.name}',
            'count': vehicle.serviceCount,
            'amount': vehicle.totalServiceAmount,
          },
      for (final vehicle in report.vehicles)
        if (vehicle.expenseCount > 0)
          {
            'metric': 'vehicle expenses: ${vehicle.name}',
            'count': vehicle.expenseCount,
            'amount': vehicle.totalExpenses,
          },
      for (final account in report.cashAccounts)
        {
          'metric': 'current cash held: ${account.name}',
          'count': '',
          'amount': account.balance,
        },
    ];
    try {
      final csv = encodeCsvRows(['metric', 'count', 'amount'], rows);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(csv, mimeType: 'text/csv')],
          fileNameOverrides: [
            'sadaqat-report-${_date(_start)}-${_date(_end)}.csv',
          ],
          subject:
              'Business report ${DateFormat('yyyy-MM-dd').format(_start)} to ${DateFormat('yyyy-MM-dd').format(_end)}',
        ),
      );
    } on PlatformException catch (error) {
      if (!mounted) return;
      AppNotification.show(
        context,
        'Could not share report CSV: ${error.message}',
        type: AppNotificationType.error,
      );
    }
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
        title: const Text('Detailed Reports'),
      ),
      body: _loading
          ? SkeletonLoading(
              child: ListView(
                padding: EdgeInsets.all(16),
                physics: NeverScrollableScrollPhysics(),
                children: [
                  SkeletonCard(height: 190),
                  SizedBox(height: 16),
                  SkeletonGrid(columns: 2, itemCount: 4),
                  SizedBox(height: 16),
                  SkeletonList(itemCount: 4),
                ],
              ),
            )
          : _error != null
          ? _errorView()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _periodPicker(),
                const SizedBox(height: 12),
                if (report != null) ...[
                  _summaryCard(report),
                  const SizedBox(height: 16),
                  _operationsCard(report),
                  const SizedBox(height: 16),
                  _vehicleBreakdown(report),
                  const SizedBox(height: 16),
                  _cashAccounts(report),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: () => _shareCsv(report),
                      icon: const Icon(Icons.share_outlined),
                      label: const Text('Share report CSV'),
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _errorView() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline,
            color: AppColors.terracotta,
            size: 36,
          ),
          const SizedBox(height: 12),
          const Text('Report could not be loaded.'),
          const SizedBox(height: 8),
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _load, child: const Text('Retry')),
        ],
      ),
    ),
  );

  Widget _periodPicker() => Column(
    children: [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final preset in ['Today', 'This month', 'All'])
            OutlinedButton(
              onPressed: () => _setPreset(preset),
              child: Text(preset),
            ),
          OutlinedButton.icon(
            onPressed: _chooseRange,
            icon: const Icon(Icons.date_range),
            label: const Text('Custom range'),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Text(
        '${DateFormat('dd/MM/yyyy').format(_start)} – ${DateFormat('dd/MM/yyyy').format(_end)}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    ],
  );

  Widget _summaryCard(BusinessReportSummary report) => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Deliveries billed',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 4),
        Text(
          'Rs. ${report.totalBilled}',
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text('${report.deliveryCount} deliveries · ${report.totalLoads} loads'),
        const Divider(height: 24),
        Text(
          'Customer payments received: Rs. ${report.totalPaid}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        Text('${report.paymentCount} payments · all recorded methods'),
        const SizedBox(height: 8),
        const Text(
          'Billed totals and payments are separate; this is not a profit report.',
          style: TextStyle(color: AppColors.inkMuted, fontSize: 12),
        ),
      ],
    ),
  );

  Widget _operationsCard(BusinessReportSummary report) => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Operational records',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        _metric(
          'Services recorded',
          report.serviceCount,
          report.totalServiceAmount,
        ),
        _metric(
          'Material purchases',
          report.purchaseCount,
          report.totalPurchases,
        ),
        _metric('Diesel purchases', report.dieselCount, report.totalDiesel),
        _metric('Expenses', report.expenseCount, report.totalExpenses),
        const SizedBox(height: 8),
        const Text(
          'Each figure is a database total for its record type. Do not add these to customer payments.',
          style: TextStyle(color: AppColors.inkMuted, fontSize: 12),
        ),
      ],
    ),
  );

  Widget _metric(String label, int count, Object amount) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(child: Text('$label · $count')),
        Text(
          'Rs. $amount',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );

  Widget _vehicleBreakdown(BusinessReportSummary report) => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Vehicle breakdown',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (report.vehicles.isEmpty)
          const Text('No vehicle activity in this period.')
        else
          for (final vehicle in report.vehicles) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(vehicle.name),
              subtitle: Text(
                [
                  if (vehicle.driverName != null &&
                      vehicle.driverName!.isNotEmpty)
                    vehicle.driverName!,
                  '${vehicle.deliveryCount} deliveries · ${vehicle.totalLoads} loads · billed Rs. ${vehicle.totalBilled}',
                  '${vehicle.serviceCount} services · recorded Rs. ${vehicle.totalServiceAmount}',
                  '${vehicle.expenseCount} expenses · Rs. ${vehicle.totalExpenses}',
                ].join('\n'),
              ),
              isThreeLine: true,
            ),
            if (vehicle != report.vehicles.last) const Divider(height: 1),
          ],
      ],
    ),
  );

  Widget _cashAccounts(BusinessReportSummary report) => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Current cash held',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        const Text(
          'Current custody balances, not period income or profit.',
          style: TextStyle(color: AppColors.inkMuted, fontSize: 12),
        ),
        const SizedBox(height: 8),
        for (final account in report.cashAccounts)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(child: Text(account.name)),
                Text(
                  'Rs. ${account.balance}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _card({required Widget child}) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(20),
    ),
    child: child,
  );
}
