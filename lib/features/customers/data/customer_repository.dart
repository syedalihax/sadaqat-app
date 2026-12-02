import 'package:supabase_flutter/supabase_flutter.dart';

import 'customer_balance.dart';

class CustomerRepository {
  const CustomerRepository(this._client);

  final SupabaseClient _client;

  Future<List<CustomerBalance>> fetchActiveCustomers() async {
    final rows = await _client
        .from('customer_balances')
        .select('customer_id,name,balance')
        .eq('is_active', true)
        .order('name');

    return rows.map(CustomerBalance.fromMap).toList(growable: false);
  }
}
