import 'package:decimal/decimal.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'home_dashboard.dart';

class HomeRepository {
  HomeRepository(this._client);

  final SupabaseClient _client;

  Future<String?> fetchDisplayName() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final row = await _client
        .from('profiles')
        .select('full_name')
        .eq('id', user.id)
        .maybeSingle();
    final name = row?['full_name']?.toString().trim();
    return name == null || name.isEmpty ? null : name;
  }

  Future<HomeDashboardSummary> fetchSummary(DateTime today) async {
    final date =
        '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final results = await Future.wait<dynamic>([
      _client
          .rpc('home_dashboard_summary', params: {'p_today': date})
          .single()
          .then<dynamic>((row) => row),
      _client
          .from('deliveries')
          .select('vehicles(type)')
          .eq('delivery_date', date)
          .isFilter('deleted_at', null)
          .then<dynamic>((rows) => rows),
      _client
          .from('services')
          .select('id')
          .eq('service_date', date)
          .isFilter('deleted_at', null)
          .then<dynamic>((rows) => rows),
      _client
          .from('customer_balances')
          .select('customer_id')
          .eq('is_active', true)
          .then<dynamic>((rows) => rows),
    ]);

    final summary = Map<String, dynamic>.from(results[0] as Map);
    final deliveries = (results[1] as List).cast<Map>();
    var dumperDeliveries = 0;
    var generalDeliveries = 0;
    final vehicleCounts = {'dumper': 0, 'tractor': 0, 'loader': 0};
    for (final delivery in deliveries) {
      final type = _relationValue(delivery['vehicles'], 'type').toLowerCase();
      if (type == 'dumper') {
        dumperDeliveries++;
        vehicleCounts['dumper'] = vehicleCounts['dumper']! + 1;
      } else {
        generalDeliveries++;
        if (type == 'tractor') {
          vehicleCounts['tractor'] = vehicleCounts['tractor']! + 1;
        } else if (type == 'loader' || type == 'bulldozer') {
          vehicleCounts['loader'] = vehicleCounts['loader']! + 1;
        }
      }
    }

    summary.addAll({
      'today_dumper_deliveries_count': dumperDeliveries,
      'today_general_deliveries_count': generalDeliveries,
      'today_general_services_count': (results[2] as List).length,
      'active_customers_count': (results[3] as List).length,
      'vehicle_counts': vehicleCounts,
    });

    return HomeDashboardSummary.fromJson(summary);
  }

  Future<List<HomeEntry>> fetchTodayEntries(DateTime today) async {
    final date =
        '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final dayStart = DateTime(today.year, today.month, today.day);
    final nextDay = DateTime(today.year, today.month, today.day + 1);

    final results = await Future.wait<dynamic>([
      _client
          .from('deliveries')
          .select(
            'id, loads, total, created_at, customers(name), items(name), vehicles(name,type)',
          )
          .eq('delivery_date', date)
          .isFilter('deleted_at', null)
          .order('created_at', ascending: false)
          .limit(6),
      _client
          .from('payments')
          .select('id, amount, created_at, customers(name)')
          .eq('payment_date', date)
          .isFilter('deleted_at', null)
          .order('created_at', ascending: false)
          .limit(6),
      _client
          .from('services')
          .select(
            'id, category, total, created_at, notes, customers(name), vehicles(name)',
          )
          .eq('service_date', date)
          .isFilter('deleted_at', null)
          .order('created_at', ascending: false)
          .limit(6),
      _client
          .from('expenses')
          .select('id, category, amount, created_at, notes, vehicles(name)')
          .eq('expense_date', date)
          .isFilter('deleted_at', null)
          .order('created_at', ascending: false)
          .limit(6),
      _client
          .from('purchases')
          .select('id, supplier, material, total, created_at, notes')
          .eq('purchase_date', date)
          .isFilter('deleted_at', null)
          .order('created_at', ascending: false)
          .limit(6),
      _client
          .from('diesel_purchases')
          .select('id, litres, total, pump_reference, created_at, notes')
          .eq('purchase_date', date)
          .isFilter('deleted_at', null)
          .order('created_at', ascending: false)
          .limit(6),
      _client
          .from('cash_ledger_entries')
          .select(
            'id, entry_type, amount, occurred_at, reference_id, notes, cash_accounts(name,kind)',
          )
          .inFilter('entry_type', ['transfer_out', 'transfer_in'])
          .gte('occurred_at', dayStart.toUtc().toIso8601String())
          .lt('occurred_at', nextDay.toUtc().toIso8601String())
          .isFilter('deleted_at', null)
          .order('occurred_at', ascending: false)
          .limit(12),
    ]);

    final deliveries = (results[0] as List).cast<Map>();
    final payments = (results[1] as List).cast<Map>();
    final services = (results[2] as List).cast<Map>();
    final expenses = (results[3] as List).cast<Map>();
    final purchases = (results[4] as List).cast<Map>();
    final dieselPurchases = (results[5] as List).cast<Map>();
    final transfers = (results[6] as List).cast<Map>();

    final entries = <HomeEntry>[];
    for (final map in deliveries) {
      final customer = _relationName(map['customers']);
      final item = _relationName(map['items']);
      final vehicle = _relationName(map['vehicles']);
      final vehicleType = _relationValue(map['vehicles'], 'type');
      final loads = int.tryParse(map['loads']?.toString() ?? '') ?? 1;
      final description = [
        if (item.isNotEmpty) '$loads $item',
        if (vehicle.isNotEmpty) vehicle,
      ].join(' ');
      entries.add(
        HomeEntry(
          id: map['id'].toString(),
          title: customer,
          subtitle: description,
          book: vehicleType == 'dumper' ? 'dumper' : 'general',
          occurredAt: DateTime.parse(map['created_at'].toString()).toLocal(),
          amount:
              Decimal.tryParse(map['total']?.toString() ?? '') ?? Decimal.zero,
          type: HomeEntryType.delivery,
        ),
      );
    }
    for (final map in payments) {
      final customer = _relationName(map['customers']);
      entries.add(
        HomeEntry(
          id: map['id'].toString(),
          title: customer,
          subtitle: '',
          book: 'payment',
          occurredAt: DateTime.parse(map['created_at'].toString()).toLocal(),
          amount:
              Decimal.tryParse(map['amount']?.toString() ?? '') ?? Decimal.zero,
          type: HomeEntryType.payment,
        ),
      );
    }
    for (final map in services) {
      entries.add(
        HomeEntry(
          id: map['id'].toString(),
          title: _relationName(map['customers']).isNotEmpty
              ? _relationName(map['customers'])
              : map['category']?.toString() ?? '',
          subtitle: _relationName(map['vehicles']),
          book: 'general',
          occurredAt: DateTime.parse(map['created_at'].toString()).toLocal(),
          amount:
              Decimal.tryParse(map['total']?.toString() ?? '') ?? Decimal.zero,
          type: HomeEntryType.service,
        ),
      );
    }
    for (final map in expenses) {
      final vehicle = _relationName(map['vehicles']);
      entries.add(
        HomeEntry(
          id: map['id'].toString(),
          title: vehicle.isNotEmpty
              ? vehicle
              : map['category']?.toString() ?? '',
          subtitle: map['category']?.toString() ?? '',
          book: 'general',
          occurredAt: DateTime.parse(map['created_at'].toString()).toLocal(),
          amount:
              Decimal.tryParse(map['amount']?.toString() ?? '') ?? Decimal.zero,
          type: HomeEntryType.expense,
        ),
      );
    }
    for (final map in purchases) {
      final purchaseTitle = [
        map['supplier']?.toString() ?? '',
        map['material']?.toString() ?? '',
      ].where((part) => part.isNotEmpty).join(' · ');
      entries.add(
        HomeEntry(
          id: map['id'].toString(),
          title: purchaseTitle,
          subtitle: '',
          book: 'general',
          occurredAt: DateTime.parse(map['created_at'].toString()).toLocal(),
          amount:
              Decimal.tryParse(map['total']?.toString() ?? '') ?? Decimal.zero,
          type: HomeEntryType.purchase,
        ),
      );
    }
    for (final map in dieselPurchases) {
      final pump = map['pump_reference']?.toString() ?? '';
      entries.add(
        HomeEntry(
          id: map['id'].toString(),
          title: pump.isNotEmpty ? pump : map['notes']?.toString() ?? '',
          subtitle: '',
          book: 'general',
          occurredAt: DateTime.parse(map['created_at'].toString()).toLocal(),
          amount:
              Decimal.tryParse(map['total']?.toString() ?? '') ?? Decimal.zero,
          type: HomeEntryType.diesel,
        ),
      );
    }

    final transfersInByReference = <String, Map>{};
    for (final map in transfers) {
      if (map['entry_type'] == 'transfer_in') {
        final reference = map['reference_id']?.toString();
        if (reference != null) transfersInByReference[reference] = map;
      }
    }
    for (final map in transfers) {
      if (map['entry_type'] != 'transfer_out') continue;
      final reference = map['reference_id']?.toString();
      if (reference == null) continue;
      final incoming = transfersInByReference[reference];
      if (incoming == null) continue;
      entries.add(
        HomeEntry(
          id: reference,
          title:
              '${_cashAccountName(map['cash_accounts'])} → '
              '${_cashAccountName(incoming['cash_accounts'])}',
          subtitle: map['notes']?.toString() ?? '',
          book: 'general',
          occurredAt: DateTime.parse(map['occurred_at'].toString()).toLocal(),
          amount:
              Decimal.tryParse(map['amount']?.toString() ?? '') ?? Decimal.zero,
          type: HomeEntryType.handover,
        ),
      );
    }
    entries.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return entries.take(6).toList();
  }

  String _cashAccountName(dynamic relation) {
    final kind = _relationValue(relation, 'kind');
    if (kind == 'business') return 'Owner';
    if (kind == 'driver') return 'Syed Ahmed';
    return _relationName(relation);
  }

  String _relationName(dynamic relation) {
    return _relationValue(relation, 'name');
  }

  String _relationValue(dynamic relation, String key) {
    if (relation is Map) return relation[key]?.toString() ?? '';
    if (relation is List && relation.isNotEmpty) {
      final first = relation.first;
      if (first is Map) return first[key]?.toString() ?? '';
    }
    return '';
  }
}
