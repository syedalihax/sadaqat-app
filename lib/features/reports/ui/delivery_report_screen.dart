import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/money.dart';
import '../data/delivery_report.dart';
import '../providers/delivery_report_providers.dart';

class DeliveryReportScreen extends ConsumerStatefulWidget {
  const DeliveryReportScreen({super.key});

  @override
  ConsumerState<DeliveryReportScreen> createState() =>
      _DeliveryReportScreenState();
}

class _DeliveryReportScreenState extends ConsumerState<DeliveryReportScreen> {
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  bool _monthly = false;

  DeliveryReportPeriod get _period => _monthly
      ? DeliveryReportPeriod.month(_selectedDate)
      : DeliveryReportPeriod.day(_selectedDate);

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateUtils.dateOnly(DateTime.now()),
    );
    if (selected != null && mounted) {
      setState(() => _selectedDate = DateUtils.dateOnly(selected));
    }
  }

  @override
  Widget build(BuildContext context) {
    final period = _period;
    final report = ref.watch(deliveryReportProvider(period));
    final periodLabel = _monthly
        ? DateFormat('MMMM yyyy').format(_selectedDate)
        : DateFormat('dd/MM/yyyy').format(_selectedDate);

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Day'),
                selected: !_monthly,
                onSelected: (selected) {
                  if (selected) setState(() => _monthly = false);
                },
              ),
              ChoiceChip(
                label: const Text('Month'),
                selected: _monthly,
                onSelected: (selected) {
                  if (selected) setState(() => _monthly = true);
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('reportPeriodButton'),
            onPressed: _selectDate,
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(periodLabel),
          ),
          const SizedBox(height: 16),
          report.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stackTrace) => _ReportLoadError(
              onRetry: () => ref.invalidate(deliveryReportProvider(period)),
            ),
            data: _buildReport,
          ),
        ],
      ),
    );
  }

  Widget _buildReport(DeliveryReport report) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Summary', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _ReportValue(
                  label: 'Deliveries',
                  value: report.deliveryCount.toString(),
                ),
                _ReportValue(
                  label: 'Loads',
                  value: report.totalLoads.toString(),
                ),
                _ReportValue(
                  label: 'Total billed',
                  value: formatMoney(report.totalBilled),
                ),
                _ReportValue(
                  label: 'Payments received',
                  value: report.paymentCount.toString(),
                ),
                _ReportValue(
                  label: 'Total paid',
                  value: formatMoney(report.totalPaid),
                  isLast: true,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Vehicle and driver report',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        if (report.vehicles.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('No deliveries for this period.'),
          )
        else
          ...report.vehicles.map(
            (vehicle) => Card(
              child: ListTile(
                title: Text(vehicle.vehicleName),
                subtitle: Text(
                  'Driver: ${_driverLabel(vehicle.driverName)}\n'
                  '${vehicle.deliveryCount} deliveries',
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${vehicle.totalLoads} loads'),
                    Text(formatMoney(vehicle.totalBilled)),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _driverLabel(String? name) {
    final trimmed = name?.trim();
    return trimmed == null || trimmed.isEmpty ? 'Not assigned' : trimmed;
  }
}

class _ReportValue extends StatelessWidget {
  const _ReportValue({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Flexible(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}

class _ReportLoadError extends StatelessWidget {
  const _ReportLoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Could not load reports. Check your internet and try again.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
