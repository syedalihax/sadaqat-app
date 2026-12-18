import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/business_dates.dart';

enum BusinessBookKind { dumper, general }

enum BusinessBookRecordKind {
  delivery,
  service,
  payment,
  purchase,
  diesel,
  expense,
  transferIn,
  transferOut,
  adjustment,
}

bool bookIncludesVehicleType(BusinessBookKind kind, String? vehicleType) =>
    kind == BusinessBookKind.dumper
    ? vehicleType == 'dumper'
    : vehicleType != 'dumper';

class BusinessBookRecord {
  const BusinessBookRecord({
    required this.id,
    required this.kind,
    required this.occurredAt,
    required this.title,
    required this.detail,
    required this.amount,
    this.direction,
  });

  final String id;
  final BusinessBookRecordKind kind;
  final DateTime occurredAt;
  final String title;
  final String detail;
  final Decimal amount;
  final int? direction;
}

class BusinessBookSnapshot {
  const BusinessBookSnapshot({
    required this.cashAccountName,
    required this.cashBalance,
    required this.records,
    required this.todayLoads,
    required this.todayCashSpent,
    required this.todayWorkTotal,
  });

  final String cashAccountName;
  final Decimal cashBalance;
  final List<BusinessBookRecord> records;
  final int todayLoads;
  final Decimal todayCashSpent;
  final Decimal todayWorkTotal;
}

class BusinessBookRepository {
  BusinessBookRepository(this._client);

  static const _pageSize = 500;
  final SupabaseClient _client;

  Future<BusinessBookSnapshot> fetch({
    required BusinessBookKind kind,
    required DateTime start,
    required DateTime end,
  }) async {
    if (start.isAfter(end)) {
      throw ArgumentError.value(start, 'start', 'Must be on or before end.');
    }

    final cashKind = kind == BusinessBookKind.dumper ? 'driver' : 'business';
    final accountRows = await _client
        .from('cash_account_balances')
        .select('id,name,balance,kind')
        .eq('kind', cashKind);
    if (accountRows.length != 1) {
      throw StateError('Expected one active $cashKind cash account.');
    }
    final account = Map<String, dynamic>.from(accountRows.single);
    final accountId = account['id'].toString();
    final fromDate = _date(start);
    final throughDate = _date(end);
    final cashFrom = DateTime.utc(start.year, start.month, start.day);
    final cashUntil = DateTime.utc(end.year, end.month, end.day + 1);

    final resultSets = await Future.wait<List<Map<String, dynamic>>>([
      _fetchAll(
        (from, to) => _client
            .from('deliveries')
            .select(
              'id,delivery_date,loads,total,notes,customers(name),items(name),vehicles(name,type)',
            )
            .isFilter('deleted_at', null)
            .gte('delivery_date', fromDate)
            .lte('delivery_date', throughDate)
            .order('delivery_date')
            .order('created_at')
            .range(from, to),
      ),
      _fetchAll(
        (from, to) => _client
            .from('services')
            .select(
              'id,service_date,category,quantity,unit,total,notes,customers(name),vehicles(name,type)',
            )
            .isFilter('deleted_at', null)
            .gte('service_date', fromDate)
            .lte('service_date', throughDate)
            .order('service_date')
            .order('created_at')
            .range(from, to),
      ),
      _fetchAll(
        (from, to) => _client
            .from('cash_ledger_entries')
            .select(
              'id,entry_type,amount,direction,occurred_at,reference_id,notes',
            )
            .eq('cash_account_id', accountId)
            .isFilter('deleted_at', null)
            .gte('occurred_at', cashFrom.toIso8601String())
            .lt('occurred_at', cashUntil.toIso8601String())
            .order('occurred_at')
            .range(from, to),
      ),
    ]);

    final deliveries = resultSets[0];
    final services = resultSets[1];
    final cashEntries = resultSets[2];
    final today = businessToday;
    var todayDeliveries = const <Map<String, dynamic>>[];
    var todayServices = const <Map<String, dynamic>>[];
    var todayCashEntries = const <Map<String, dynamic>>[];
    if (kind == BusinessBookKind.dumper || kind == BusinessBookKind.general) {
      final startDate = DateTime(start.year, start.month, start.day);
      final endDate = DateTime(end.year, end.month, end.day);
      final includesToday =
          !today.isBefore(startDate) && !today.isAfter(endDate);
      if (includesToday) {
        todayDeliveries = deliveries;
        todayServices = services;
        todayCashEntries = cashEntries;
      } else {
        final todayDate = _date(today);
        final todayFrom = DateTime.utc(today.year, today.month, today.day);
        final todayUntil = DateTime.utc(today.year, today.month, today.day + 1);
        final dailySets = await Future.wait<List<Map<String, dynamic>>>([
          _fetchAll(
            (from, to) => _client
                .from('deliveries')
                .select('id,delivery_date,loads,total,vehicles(name,type)')
                .isFilter('deleted_at', null)
                .gte('delivery_date', todayDate)
                .lte('delivery_date', todayDate)
                .order('created_at')
                .range(from, to),
          ),
          _fetchAll(
            (from, to) => _client
                .from('services')
                .select('id,service_date,total,vehicles(name,type)')
                .isFilter('deleted_at', null)
                .gte('service_date', todayDate)
                .lte('service_date', todayDate)
                .order('created_at')
                .range(from, to),
          ),
          _fetchAll(
            (from, to) => _client
                .from('cash_ledger_entries')
                .select('entry_type,amount,direction,occurred_at')
                .eq('cash_account_id', accountId)
                .isFilter('deleted_at', null)
                .gte('occurred_at', todayFrom.toIso8601String())
                .lt('occurred_at', todayUntil.toIso8601String())
                .order('occurred_at')
                .range(from, to),
          ),
        ]);
        todayDeliveries = dailySets[0];
        todayServices = dailySets[1];
        todayCashEntries = dailySets[2];
      }
    }
    final paymentIds = _references(cashEntries, 'payment');
    final expenseIds = _references(cashEntries, 'expense');
    final detailSets = await Future.wait<List<Map<String, dynamic>>>([
      _fetchReferences(
        'payments',
        'id,customers(name),method,notes',
        paymentIds,
      ),
      _fetchReferences(
        'purchases',
        'id,supplier,material,quantity,unit,notes',
        expenseIds,
      ),
      _fetchReferences(
        'diesel_purchases',
        'id,litres,rate,pump_reference,notes',
        expenseIds,
      ),
      _fetchReferences('expenses', 'id,category,notes', expenseIds),
    ]);

    final payments = _indexById(detailSets[0]);
    final purchases = _indexById(detailSets[1]);
    final dieselPurchases = _indexById(detailSets[2]);
    final expenses = _indexById(detailSets[3]);
    final records = <BusinessBookRecord>[
      for (final row in deliveries)
        if (_belongsToBook(row['vehicles'], kind)) _deliveryRecord(row),
      for (final row in services)
        if (_belongsToBook(row['vehicles'], kind)) _serviceRecord(row),
      for (final row in cashEntries)
        _cashRecord(row, payments, purchases, dieselPurchases, expenses),
    ]..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));

    return BusinessBookSnapshot(
      cashAccountName: account['name'].toString(),
      cashBalance: Decimal.parse(account['balance'].toString()),
      records: records,
      todayLoads: todayDeliveries
          .where((row) => _belongsToBook(row['vehicles'], kind))
          .fold<int>(
            0,
            (total, row) => total + int.parse(row['loads'].toString()),
          ),
      todayCashSpent: todayCashEntries
          .where(
            (row) =>
                row['entry_type'] == 'expense' &&
                int.parse(row['direction'].toString()) == -1,
          )
          .fold<Decimal>(
            Decimal.zero,
            (total, row) => total + Decimal.parse(row['amount'].toString()),
          ),
      todayWorkTotal: kind == BusinessBookKind.general
          ? todayDeliveries
                    .where((row) => _belongsToBook(row['vehicles'], kind))
                    .fold<Decimal>(
                      Decimal.zero,
                      (total, row) =>
                          total + Decimal.parse(row['total'].toString()),
                    ) +
                todayServices
                    .where((row) => _belongsToBook(row['vehicles'], kind))
                    .fold<Decimal>(
                      Decimal.zero,
                      (total, row) =>
                          total + Decimal.parse(row['total'].toString()),
                    )
          : Decimal.zero,
    );
  }

  bool _belongsToBook(dynamic vehicle, BusinessBookKind kind) {
    final type = _relation(vehicle, 'type');
    return bookIncludesVehicleType(kind, type.isEmpty ? null : type);
  }

  BusinessBookRecord _deliveryRecord(Map<String, dynamic> row) {
    final customer = _relation(row['customers'], 'name');
    final item = _relation(row['items'], 'name');
    final vehicle = _relation(row['vehicles'], 'name');
    final loads = int.parse(row['loads'].toString());
    final notes = row['notes']?.toString().trim() ?? '';
    final details = <String>[
      if (item.isNotEmpty) item,
      if (vehicle.isNotEmpty) vehicle else 'Customer pickup',
      '$loads ${loads == 1 ? 'load' : 'loads'}',
      if (notes.isNotEmpty) notes,
    ];
    return BusinessBookRecord(
      id: 'delivery-${row['id']}',
      kind: BusinessBookRecordKind.delivery,
      occurredAt: DateTime.parse(row['delivery_date'].toString()),
      title: customer.isEmpty ? 'Delivery' : customer,
      detail: details.join(' · '),
      amount: Decimal.parse(row['total'].toString()),
    );
  }

  BusinessBookRecord _serviceRecord(Map<String, dynamic> row) {
    final customer = _relation(row['customers'], 'name');
    final vehicle = _relation(row['vehicles'], 'name');
    final quantity = row['quantity']?.toString();
    final unit = row['unit']?.toString();
    final notes = row['notes']?.toString().trim() ?? '';
    final details = <String>[
      if (customer.isNotEmpty) customer,
      if (vehicle.isNotEmpty) vehicle,
      if (quantity != null && quantity.isNotEmpty)
        '$quantity ${unit ?? ''}'.trim(),
      if (notes.isNotEmpty) notes,
    ];
    return BusinessBookRecord(
      id: 'service-${row['id']}',
      kind: BusinessBookRecordKind.service,
      occurredAt: DateTime.parse(row['service_date'].toString()),
      title: row['category']?.toString() ?? 'Service',
      detail: details.isEmpty ? 'Service record' : details.join(' · '),
      amount: Decimal.parse(row['total'].toString()),
    );
  }

  BusinessBookRecord _cashRecord(
    Map<String, dynamic> row,
    Map<String, Map<String, dynamic>> payments,
    Map<String, Map<String, dynamic>> purchases,
    Map<String, Map<String, dynamic>> dieselPurchases,
    Map<String, Map<String, dynamic>> expenses,
  ) {
    final entryType = row['entry_type'].toString();
    final reference = row['reference_id']?.toString();
    final payment = reference == null ? null : payments[reference];
    final purchase = reference == null ? null : purchases[reference];
    final diesel = reference == null ? null : dieselPurchases[reference];
    final expense = reference == null ? null : expenses[reference];
    final notes = _firstText([
      payment?['notes'],
      purchase?['notes'],
      diesel?['notes'],
      expense?['notes'],
      row['notes'],
    ]);
    final kind = switch (entryType) {
      'payment' => BusinessBookRecordKind.payment,
      'transfer_in' => BusinessBookRecordKind.transferIn,
      'transfer_out' => BusinessBookRecordKind.transferOut,
      'adjustment' => BusinessBookRecordKind.adjustment,
      _ when purchase != null => BusinessBookRecordKind.purchase,
      _ when diesel != null => BusinessBookRecordKind.diesel,
      _ => BusinessBookRecordKind.expense,
    };
    final title = switch (kind) {
      BusinessBookRecordKind.payment =>
        _relation(payment?['customers'], 'name').isEmpty
            ? 'Payment received'
            : 'Payment · ${_relation(payment?['customers'], 'name')}',
      BusinessBookRecordKind.purchase =>
        '${purchase?['supplier'] ?? 'Supplier'} · ${purchase?['material'] ?? 'Purchase'}',
      BusinessBookRecordKind.diesel => 'Diesel purchase',
      BusinessBookRecordKind.expense =>
        expense?['category']?.toString() ?? 'Cash expense',
      BusinessBookRecordKind.transferIn => 'Cash handover received',
      BusinessBookRecordKind.transferOut => 'Cash handover sent',
      BusinessBookRecordKind.adjustment => 'Cash adjustment',
      _ => 'Cash activity',
    };
    final extra = switch (kind) {
      BusinessBookRecordKind.payment =>
        payment?['method']?.toString() ?? 'Cash',
      BusinessBookRecordKind.purchase => _quantityDetail(
        purchase?['quantity'],
        purchase?['unit'],
      ),
      BusinessBookRecordKind.diesel =>
        diesel == null ? '' : '${diesel['litres']} L · Rs. ${diesel['rate']}/L',
      _ => '',
    };
    final direction = int.parse(row['direction'].toString());
    return BusinessBookRecord(
      id: 'cash-${row['id']}',
      kind: kind,
      occurredAt: DateTime.parse(row['occurred_at'].toString()).toLocal(),
      title: title,
      detail: [extra, notes].where((value) => value.isNotEmpty).join(' · '),
      amount: Decimal.parse(row['amount'].toString()),
      direction: direction,
    );
  }

  String _quantityDetail(dynamic quantity, dynamic unit) {
    if (quantity == null) return '';
    final value = quantity.toString();
    final unitName = unit?.toString() ?? '';
    return unitName.isEmpty ? value : '$value $unitName';
  }

  String _firstText(List<dynamic> values) {
    for (final value in values) {
      final text = value?.toString().trim() ?? '';
      if (text.isNotEmpty) return text;
    }
    return '';
  }

  String _relation(dynamic relation, String key) {
    if (relation is Map) return relation[key]?.toString() ?? '';
    if (relation is List && relation.isNotEmpty && relation.first is Map) {
      return (relation.first as Map)[key]?.toString() ?? '';
    }
    return '';
  }

  List<String> _references(
    List<Map<String, dynamic>> entries,
    String entryType,
  ) => entries
      .where((entry) => entry['entry_type'] == entryType)
      .map((entry) => entry['reference_id']?.toString() ?? '')
      .where((id) => id.isNotEmpty)
      .toSet()
      .toList(growable: false);

  Map<String, Map<String, dynamic>> _indexById(
    List<Map<String, dynamic>> rows,
  ) => {for (final row in rows) row['id'].toString(): row};

  Future<List<Map<String, dynamic>>> _fetchReferences(
    String table,
    String columns,
    List<String> ids,
  ) async {
    if (ids.isEmpty) return const [];
    const filterChunkSize = 100;
    final rows = <Map<String, dynamic>>[];
    for (var start = 0; start < ids.length; start += filterChunkSize) {
      final chunk = ids.skip(start).take(filterChunkSize).toList();
      rows.addAll(
        await _fetchAll(
          (from, to) => _client
              .from(table)
              .select(columns)
              .inFilter('id', chunk)
              .order('id')
              .range(from, to),
        ),
      );
    }
    return rows;
  }

  Future<List<Map<String, dynamic>>> _fetchAll(
    Future<List<Map<String, dynamic>>> Function(int from, int to) fetchPage,
  ) async {
    final rows = <Map<String, dynamic>>[];
    var offset = 0;
    while (true) {
      final page = await fetchPage(offset, offset + _pageSize - 1);
      rows.addAll(page.map((row) => Map<String, dynamic>.from(row)));
      if (page.length < _pageSize) return rows;
      offset += page.length;
    }
  }

  String _date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}

final businessBookRepositoryProvider = Provider<BusinessBookRepository>(
  (ref) => BusinessBookRepository(Supabase.instance.client),
);
