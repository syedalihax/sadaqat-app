// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../../../core/utils/business_dates.dart';
import '../data/cash_repository.dart';

class CashTransferHistoryScreen extends StatefulWidget {
  const CashTransferHistoryScreen({super.key});

  @override
  State<CashTransferHistoryScreen> createState() =>
      _CashTransferHistoryScreenState();
}

class _CashTransferHistoryScreenState extends State<CashTransferHistoryScreen> {
  late final _repository = CashRepository(Supabase.instance.client);
  late DateTime _from = _initialFromDate();
  DateTime _through = businessToday;
  List<CashTransferRecord> _transfers = const [];
  bool _loading = true;
  String? _error;

  DateTime _initialFromDate() {
    final date = businessToday.subtract(const Duration(days: 29));
    return date.isBefore(earliestBusinessDate) ? earliestBusinessDate : date;
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final transfers = await _repository.fetchTransfers(
        from: _from,
        through: _through,
      );
      if (!mounted) return;
      setState(() {
        _transfers = transfers;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Cash handover history load nahi hui: $error';
        _loading = false;
      });
    }
  }

  Future<void> _chooseRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: earliestBusinessDate,
      lastDate: businessDatePickerLastDate(
        futureWindow: const Duration(days: 365),
      ),
      initialDateRange: DateTimeRange(start: _from, end: _through),
    );
    if (range == null) return;
    setState(() {
      _from = range.start;
      _through = range.end;
    });
    await _load();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Cash Handover History'),
        actions: [
          IconButton(
            tooltip: 'New handover',
            onPressed: () => context.push('/cash'),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton.icon(
              onPressed: _chooseRange,
              icon: const Icon(Icons.date_range),
              label: Text('${_formatDate(_from)} – ${_formatDate(_through)}'),
            ),
          ),
          Expanded(
            child: _loading
                ? SkeletonLoading(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: SkeletonList(itemCount: 6),
                    ),
                  )
                : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_error!, textAlign: TextAlign.center),
                          TextButton(
                            onPressed: _load,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                : _transfers.isEmpty
                ? const Center(
                    child: Text('No cash handovers in this date range.'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: _transfers.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final transfer = _transfers[index];
                      return Card(
                        color: AppColors.surfaceCard,
                        child: ListTile(
                          title: Text(
                            '${transfer.fromAccount} → ${transfer.toAccount}',
                          ),
                          subtitle: Text(
                            '${_formatDate(transfer.occurredAt.toLocal())}'
                            '${transfer.notes == null || transfer.notes!.isEmpty ? '' : ' · ${transfer.notes}'}',
                          ),
                          trailing: Text(
                            'Rs. ${transfer.amount}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          onTap: () =>
                              context.push('/cash/complete/${transfer.id}'),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
