import 'dart:async';
import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthException, AuthRetryableFetchException, PostgrestException;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/business_dates.dart';
import '../data/business_book_repository.dart';

class BusinessBookScreen extends ConsumerStatefulWidget {
  const BusinessBookScreen({super.key, required this.kind});

  final BusinessBookKind kind;

  @override
  ConsumerState<BusinessBookScreen> createState() => _BusinessBookScreenState();
}

class _BusinessBookScreenState extends ConsumerState<BusinessBookScreen> {
  late DateTime _start = businessToday;
  late DateTime _end = businessToday;
  BusinessBookSnapshot? _snapshot;
  String? _error;
  bool _loading = true;

  bool get _isDumper => widget.kind == BusinessBookKind.dumper;
  String get _title => _isDumper ? 'Dumper Book' : 'General Book';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final snapshot = await ref
          .read(businessBookRepositoryProvider)
          .fetch(kind: widget.kind, start: _start, end: _end);
      if (!mounted) return;
      setState(() {
        _snapshot = snapshot;
        _loading = false;
      });
    } on AuthRetryableFetchException catch (error) {
      _loadError('Connection failed: $error');
    } on SocketException catch (error) {
      _loadError('Connection failed: $error');
    } on TimeoutException catch (error) {
      _loadError('Book request timed out: $error');
    } on AuthException catch (error) {
      _loadError('Authentication error: $error');
    } on PostgrestException catch (error) {
      _loadError('Database book query failed: ${error.message}');
    } on StateError catch (error) {
      _loadError(error.message);
    } on FormatException catch (error) {
      _loadError('Book data was invalid: $error');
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

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(_title),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _errorView()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _cashCard(snapshot!),
                const SizedBox(height: 16),
                _actions(),
                const SizedBox(height: 16),
                _dateFilters(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Records',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      '${DateFormat('dd/MM/yyyy').format(_start)} – ${DateFormat('dd/MM/yyyy').format(_end)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (snapshot.records.isEmpty)
                  _emptyState()
                else
                  ...snapshot.records.map(_recordTile),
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
          const Text('Book data could not be loaded.'),
          const SizedBox(height: 8),
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _load, child: const Text('Retry')),
        ],
      ),
    ),
  );

  Widget _cashCard(BusinessBookSnapshot snapshot) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: _isDumper ? AppColors.terracotta : AppColors.charcoal,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Current cash held · ${snapshot.cashAccountName}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Rs. ${snapshot.cashBalance}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Balance supplied by the database; it is not profit.',
          style: TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    ),
  );

  Widget _actions() => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      FilledButton.icon(
        onPressed: () => context.push('/deliveries/new'),
        icon: const Icon(Icons.add),
        label: const Text('New delivery'),
      ),
      OutlinedButton.icon(
        onPressed: () => context.push('/cash'),
        icon: const Icon(Icons.swap_horiz),
        label: const Text('Cash handover'),
      ),
      OutlinedButton.icon(
        onPressed: () => context.push('/operations'),
        icon: const Icon(Icons.receipt_long_outlined),
        label: const Text('Expenses'),
      ),
      if (!_isDumper)
        OutlinedButton.icon(
          onPressed: () => context.push('/services'),
          icon: const Icon(Icons.handyman_outlined),
          label: const Text('Services'),
        ),
    ],
  );

  Widget _dateFilters() => Wrap(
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
  );

  Widget _recordTile(BusinessBookRecord record) {
    final sign = record.direction == 1
        ? '+ '
        : record.direction == -1
        ? '- '
        : '';
    final color = record.direction == 1
        ? AppColors.tealDeep
        : record.direction == -1
        ? AppColors.terracotta
        : AppColors.ink;
    return Card(
      color: AppColors.surfaceCard,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _recordBackground(record.kind),
          foregroundColor: color,
          child: Icon(_recordIcon(record.kind)),
        ),
        title: Text(
          record.title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          [
            DateFormat(
              record.kind == BusinessBookRecordKind.delivery ||
                      record.kind == BusinessBookRecordKind.service
                  ? 'dd/MM/yyyy'
                  : 'dd/MM/yyyy · hh:mm a',
            ).format(record.occurredAt),
            record.detail,
          ].where((part) => part.isNotEmpty).join('\n'),
        ),
        isThreeLine: record.detail.isNotEmpty,
        trailing: Text(
          '${sign}Rs. ${record.amount}',
          style: TextStyle(color: color, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  Widget _emptyState() => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(20),
    ),
    child: const Column(
      children: [
        Icon(Icons.inbox_outlined, size: 36, color: AppColors.inkMuted),
        SizedBox(height: 8),
        Text('No records for this period.'),
      ],
    ),
  );

  IconData _recordIcon(BusinessBookRecordKind kind) => switch (kind) {
    BusinessBookRecordKind.delivery => Icons.local_shipping_outlined,
    BusinessBookRecordKind.service => Icons.handyman_outlined,
    BusinessBookRecordKind.payment => Icons.payments_outlined,
    BusinessBookRecordKind.purchase => Icons.shopping_bag_outlined,
    BusinessBookRecordKind.diesel => Icons.local_gas_station_outlined,
    BusinessBookRecordKind.expense => Icons.receipt_long_outlined,
    BusinessBookRecordKind.transferIn ||
    BusinessBookRecordKind.transferOut => Icons.swap_horiz,
    BusinessBookRecordKind.adjustment => Icons.tune,
  };

  Color _recordBackground(BusinessBookRecordKind kind) => switch (kind) {
    BusinessBookRecordKind.delivery => AppColors.terracottaClay,
    BusinessBookRecordKind.service => AppColors.amberClay,
    BusinessBookRecordKind.payment => AppColors.tealClay,
    BusinessBookRecordKind.purchase ||
    BusinessBookRecordKind.diesel ||
    BusinessBookRecordKind.expense => AppColors.amberClay,
    BusinessBookRecordKind.transferIn ||
    BusinessBookRecordKind.transferOut => AppColors.surfaceSoft,
    BusinessBookRecordKind.adjustment => AppColors.surfaceSoft,
  };
}
