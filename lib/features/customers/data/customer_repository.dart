import 'package:supabase_flutter/supabase_flutter.dart';

import 'customer_balance.dart';

class CustomerRepository {
  const CustomerRepository(this._client);

  final SupabaseClient _client;

  Future<List<CustomerBalance>> fetchActiveCustomers() async {
    final rows = await _client
        .from('customer_balances')
        .select('customer_id,name,phone,balance')
        .eq('is_active', true)
        .order('name');

    return rows.map(CustomerBalance.fromMap).toList(growable: false);
  }

  Future<void> saveCustomer({
    String? id,
    required String name,
    String? phone,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Customer name is required.');
    }

    final trimmedPhone = phone?.trim();
    final values = {
      'name': trimmedName,
      'phone': trimmedPhone == null || trimmedPhone.isEmpty
          ? null
          : trimmedPhone,
    };

    if (id == null) {
      await _client.from('customers').insert(values);
      return;
    }

    await _client.from('customers').update(values).eq('id', id);
  }
}
