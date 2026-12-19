// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../../../core/utils/business_dates.dart';

class _OperationHistoryItem {
  const _OperationHistoryItem({
    required this.date,
    required this.title,
    required this.details,
    required this.amount,
    required this.custodian,
  });

  final DateTime date;
  final String title;
  final String details;
  final String amount;
  final String? custodian;
}

class OperationsHistoryScreen extends StatefulWidget {
  const OperationsHistoryScreen({super.key});

  @override
  State<OperationsHistoryScreen> createState() =>
      _OperationsHistoryScreenState();
}

class _OperationsHistoryScreenState extends State<OperationsHistoryScreen> {
  late DateTime _from = _initialFromDate();
  DateTime _to = businessToday;
  List<_OperationHistoryItem> _items = const [];
  bool _loading = true;
  String? _error;

  DateTime _initialFromDate() {
    final candidate = businessToday.subtract(const Duration(days: 29));
    return candidate.isBefore(earliestBusinessDate)
        ? earliestBusinessDate
        : candidate;
  }

  String _dateString(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  DateTime _requiredDate(dynamic value, String recordType) =>
      _parseDate(value) ??
      (throw StateError('$recordType has an invalid business date.'));

  String _requiredAmount(dynamic value, String recordType) {
    final amount = value?.toString();
    if (amount == null || amount.isEmpty) {
      throw StateError('$recordType has no recorded amount.');
    }
    return amount;
  }

  String? _relationName(dynamic value) {
    if (value is Map) return value['name']?.toString();
    if (value is List && value.isNotEmpty && value.first is Map) {
      return (value.first as Map)['name']?.toString();
    }
    return null;
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final client = Supabase.instance.client;
      final from = _dateString(_from);
      final to = _dateString(_to);
      final results = await Future.wait([
        client
            .from('purchases')
            .select(
              'purchase_date,supplier,material,quantity,unit,total,notes,cash_accounts(name)',
            )
            .isFilter('deleted_at', null)
            .gte('purchase_date', from)
            .lte('purchase_date', to)
            .order('purchase_date', ascending: false),
        client
            .from('diesel_purchases')
            .select(
              'purchase_date,litres,rate,total,saving,pump_reference,notes,cash_accounts(name)',
            )
            .isFilter('deleted_at', null)
            .gte('purchase_date', from)
            .lte('purchase_date', to)
            .order('purchase_date', ascending: false),
        client
            .from('expenses')
            .select(
              'expense_date,category,amount,notes,cash_accounts(name),vehicles(name)',
            )
            .isFilter('deleted_at', null)
            .gte('expense_date', from)
            .lte('expense_date', to)
            .order('expense_date', ascending: false),
      ]);

      final items = <_OperationHistoryItem>[];
      for (final raw in results[0] as List) {
        final row = Map<String, dynamic>.from(raw as Map);
        final date = _requiredDate(row['purchase_date'], 'Material purchase');
        final quantity = row['quantity'];
        final unit = row['unit']?.toString() ?? '';
        items.add(
          _OperationHistoryItem(
            date: date,
            title: 'Material purchase',
            details:
                [
                      row['supplier']?.toString(),
                      row['material']?.toString(),
                      if (quantity != null) '$quantity ${unit.trim()}'.trim(),
                      row['notes']?.toString(),
                    ]
                    .whereType<String>()
                    .where((value) => value.isNotEmpty)
                    .join(' · '),
            amount: _requiredAmount(row['total'], 'Material purchase'),
            custodian: _relationName(row['cash_accounts']),
          ),
        );
      }
      for (final raw in results[1] as List) {
        final row = Map<String, dynamic>.from(raw as Map);
        final date = _requiredDate(row['purchase_date'], 'Diesel purchase');
        items.add(
          _OperationHistoryItem(
            date: date,
            title: 'Diesel purchase',
            details:
                [
                      '${row['litres']} L at Rs. ${row['rate']}/L',
                      if (row['pump_reference'] != null)
                        'Pump ${row['pump_reference']}',
                      if (row['saving'] != null &&
                          row['saving'].toString() != '0')
                        'Saving Rs. ${row['saving']}',
                      row['notes']?.toString(),
                    ]
                    .whereType<String>()
                    .where((value) => value.isNotEmpty)
                    .join(' · '),
            amount: _requiredAmount(row['total'], 'Diesel purchase'),
            custodian: _relationName(row['cash_accounts']),
          ),
        );
      }
      for (final raw in results[2] as List) {
        final row = Map<String, dynamic>.from(raw as Map);
        final date = _requiredDate(row['expense_date'], 'Expense');
        final vehicle = _relationName(row['vehicles']);
        items.add(
          _OperationHistoryItem(
            date: date,
            title: row['category']?.toString() ?? 'Expense',
            details:
                [
                      if (vehicle != null && vehicle.isNotEmpty) vehicle,
                      row['notes']?.toString(),
                    ]
                    .whereType<String>()
                    .where((value) => value.isNotEmpty)
                    .join(' · '),
            amount: _requiredAmount(row['amount'], 'Expense'),
            custodian: _relationName(row['cash_accounts']),
          ),
        );
      }
      items.sort((a, b) => b.date.compareTo(a.date));
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'History load nahi hui: $error';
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
      initialDateRange: DateTimeRange(start: _from, end: _to),
    );
    if (range == null) return;
    setState(() {
      _from = range.start;
      _to = range.end;
    });
    await _load();
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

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
        title: const Text('Operations History'),
        actions: [
          IconButton(
            tooltip: 'Add operation',
            onPressed: () => context.push('/operations'),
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
              label: Text('${_formatDate(_from)} – ${_formatDate(_to)}'),
            ),
          ),
          Expanded(
            child: _loading
                ? SkeletonLoading(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: SkeletonList(itemCount: 7),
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
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: _load,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                : _items.isEmpty
                ? const Center(child: Text('No operations in this date range.'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: _items.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  'Rs. ${item.amount}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatDate(item.date),
                              style: const TextStyle(
                                color: AppColors.inkMuted,
                                fontSize: 12,
                              ),
                            ),
                            if (item.details.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(item.details),
                            ],
                            if (item.custodian != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Cash custodian: ${item.custodian}',
                                style: const TextStyle(
                                  color: AppColors.inkMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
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
