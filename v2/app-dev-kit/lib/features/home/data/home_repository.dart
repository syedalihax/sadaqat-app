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
    final response = await _client
        .rpc('home_dashboard_summary', params: {'p_today': date})
        .single();
    return HomeDashboardSummary.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  Future<List<HomeEntry>> fetchTodayEntries(DateTime today) async {
    final date =
        '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    final deliveries = await _client
        .from('deliveries')
        .select(
          'id, loads, total, created_at, customers(name), items(name), vehicles(name)',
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
      final loads = int.tryParse(map['loads']?.toString() ?? '') ?? 1;
      entries.add(
        HomeEntry(
          id: map['id'].toString(),
          title: customer.isEmpty ? 'Delivery' : customer,
          subtitle:
              '$item · $vehicle · ${loads == 1 ? '1 load' : '$loads loads'}',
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
          title: customer.isEmpty ? 'Payment' : customer,
          subtitle: 'Payment received',
          amount:
              Decimal.tryParse(map['amount']?.toString() ?? '') ?? Decimal.zero,
          isPayment: true,
        ),
      );
    }
    return entries.length > 5 ? entries.sublist(0, 5) : entries;
  }

  String _relationName(dynamic relation) {
    if (relation is Map) return relation['name']?.toString() ?? '';
    if (relation is List && relation.isNotEmpty) {
      final first = relation.first;
      if (first is Map) return first['name']?.toString() ?? '';
    }
    return '';
  }
}
