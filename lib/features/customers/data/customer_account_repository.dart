import 'package:supabase_flutter/supabase_flutter.dart';

import 'customer_account.dart';
import '../../payments/data/customer_payment.dart';

class CustomerAccountRepository {
  const CustomerAccountRepository(this._client);

  final SupabaseClient _client;

  Future<CustomerAccount> fetchAccount(String customerId) async {
    final summary = await _client
        .from('customer_balances')
        .select('customer_id,name,total_billed,total_paid,balance')
        .eq('customer_id', customerId)
        .maybeSingle();
    if (summary == null) {
      throw StateError('Customer account was not found.');
    }

    final rows = await _client
        .from('deliveries')
        .select(
          'id,delivery_date,item_id,loads,quantity,unit,rate,total,'
          'vehicle_id,mark,variant,notes,items(name),vehicles(name)',
        )
        .eq('customer_id', customerId)
        .isFilter('deleted_at', null)
        .order('delivery_date', ascending: false)
        .order('created_at', ascending: false);

    final deliveries = rows
        .map(CustomerAccountDelivery.fromMap)
        .toList(growable: false);
    final paymentRows = await _client
        .from('payments')
        .select('id,payment_date,amount,method,notes')
        .eq('customer_id', customerId)
        .isFilter('deleted_at', null)
        .order('payment_date', ascending: false)
        .order('created_at', ascending: false);
    final payments = paymentRows
        .map(CustomerPayment.fromMap)
        .toList(growable: false);
    return CustomerAccount.fromMap(summary, deliveries, payments: payments);
  }
}
