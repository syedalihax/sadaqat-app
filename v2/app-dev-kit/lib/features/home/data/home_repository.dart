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

    final deliveries = await _client
        .from('deliveries')
        .select(
          'id, loads, total, created_at, customers(name), items(name), vehicles(name,type)',
        )
        .eq('delivery_date', date)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false)
        .limit(5);

    final payments = await _client
        .from('payments')
        .select('id, amount, created_at, customers(name)')
        .eq('payment_date', date)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false)
        .limit(5);

    final entries = <HomeEntry>[];
    for (final raw in deliveries) {
      final map = raw as Map;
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
          isPayment: false,
        ),
      );
    }
    for (final raw in payments) {
      final map = raw as Map;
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
          isPayment: true,
        ),
      );
    }
    entries.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return entries.take(5).toList();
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
