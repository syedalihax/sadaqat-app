import 'package:decimal/decimal.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'customer.dart';

class CustomerRepository {
  CustomerRepository(this._client);

  final SupabaseClient _client;

  Future<List<CustomerSummary>> fetchCustomers() async {
    final rows = await _client
        .from('customer_balances')
        .select(
          'customer_id,name,phone,is_active,total_billed,total_paid,balance',
        )
        .eq('is_active', true)
        .order('name');
    return [
      for (final raw in rows)
        CustomerSummary.fromJson(Map<String, dynamic>.from(raw as Map)),
    ];
  }

  Future<List<CustomerSummary>> fetchArchivedCustomers() async {
    final rows = await _client
        .from('customers')
        .select('id,name,phone,is_active')
        .not('deleted_at', 'is', null)
        .order('name');
    return [
      for (final raw in rows)
        CustomerSummary(
          id: (raw as Map)['id'].toString(),
          name: raw['name']?.toString() ?? '',
          phone: raw['phone']?.toString() ?? '',
          isActive: false,
          totalBilled: Decimal.zero,
          totalPaid: Decimal.zero,
          balance: Decimal.zero,
        ),
    ];
  }

  Future<void> addCustomer({
    required String name,
    required String phone,
    required String address,
    required String notes,
  }) async {
    await _client.from('customers').insert({
      'name': name.trim(),
      'phone': phone.trim(),
      'address': address.trim(),
      'notes': notes.trim(),
      'is_active': true,
    });
  }

  Future<void> updateCustomer({
    required String id,
    required String name,
    required String phone,
    required String address,
    required String notes,
  }) async {
    await _client
        .from('customers')
        .update({
          'name': name.trim(),
          'phone': phone.trim(),
          'address': address.trim(),
          'notes': notes.trim(),
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', id);
  }

  Future<void> archiveCustomer(String id) async {
    final user = _client.auth.currentUser;
    await _client
        .from('customers')
        .update({
          'is_active': false,
          'deleted_at': DateTime.now().toUtc().toIso8601String(),
          'deleted_by': user?.id,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', id);
  }

  Future<void> restoreCustomer(String id) async {
    await _client
        .from('customers')
        .update({
          'is_active': true,
          'deleted_at': null,
          'deleted_by': null,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', id);
  }

  Future<CustomerSummary?> fetchCustomer(String id) async {
    final row = await _client
        .from('customer_balances')
        .select(
          'customer_id,name,phone,is_active,total_billed,total_paid,balance',
        )
        .eq('customer_id', id)
        .maybeSingle();
    if (row == null) return null;
    return CustomerSummary.fromJson(Map<String, dynamic>.from(row));
  }

  Future<CustomerSummary?> fetchCustomerDetails(String id) async {
    final row = await _client
        .from('customers')
        .select('id,name,phone,address,notes,is_active')
        .eq('id', id)
        .isFilter('deleted_at', null)
        .maybeSingle();
    if (row == null) return null;
    return CustomerSummary(
      id: row['id'].toString(),
      name: row['name']?.toString() ?? '',
      phone: row['phone']?.toString() ?? '',
      isActive: row['is_active'] as bool? ?? true,
      totalBilled: Decimal.zero,
      totalPaid: Decimal.zero,
      balance: Decimal.zero,
      address: row['address']?.toString() ?? '',
      notes: row['notes']?.toString() ?? '',
    );
  }

  Future<List<CustomerAccountEntry>> fetchAccountEntries(String id) async {
    final deliveries = await _client
        .from('deliveries')
        .select(
          'id, delivery_date, loads, total, created_at, items(name), vehicles(name)',
        )
        .eq('customer_id', id)
        .isFilter('deleted_at', null)
        .order('delivery_date', ascending: false)
        .limit(100);

    final payments = await _client
        .from('payments')
        .select('id, payment_date, amount, notes, created_at')
        .eq('customer_id', id)
        .isFilter('deleted_at', null)
        .order('payment_date', ascending: false)
        .limit(100);

    final entries = <CustomerAccountEntry>[];
    for (final raw in deliveries) {
      final map = raw as Map;
      final item = _relationName(map['items']);
      final vehicle = _relationName(map['vehicles']);
      entries.add(
        CustomerAccountEntry(
          id: 'd-${map['id']}',
          title: item.isEmpty ? 'Delivery' : item,
          subtitle:
              '${map['delivery_date']} · ${vehicle.isEmpty ? 'customer pickup' : vehicle}',
          amount:
              Decimal.tryParse(map['total']?.toString() ?? '') ?? Decimal.zero,
          isPayment: false,
          occurredAt:
              DateTime.tryParse(map['delivery_date']?.toString() ?? '') ??
              DateTime.now(),
        ),
      );
    }
    for (final raw in payments) {
      final map = raw as Map;
      entries.add(
        CustomerAccountEntry(
          id: 'p-${map['id']}',
          title: 'Payment',
          subtitle: map['payment_date']?.toString() ?? '',
          amount:
              Decimal.tryParse(map['amount']?.toString() ?? '') ?? Decimal.zero,
          isPayment: true,
          occurredAt:
              DateTime.tryParse(map['payment_date']?.toString() ?? '') ??
              DateTime.now(),
        ),
      );
    }
    return entries;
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
