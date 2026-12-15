import 'package:decimal/decimal.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class PaymentRepository {
  PaymentRepository(this._client);

  final SupabaseClient _client;

  Future<String> recordPayment({
    required String customerId,
    required DateTime date,
    required Decimal amount,
    required String method,
    required String notes,
  }) async {
    final paymentId = const Uuid().v4();
    await _client.rpc(
      'record_customer_payment',
      params: {
        'p_payment_id': paymentId,
        'p_customer_id': customerId,
        'p_payment_date':
            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
        'p_amount': amount.toString(),
        'p_method': method,
        'p_notes': notes,
        'p_manual_allocations': <Map<String, dynamic>>[],
      },
    );
    return paymentId;
  }

  Future<List<Map<String, dynamic>>> fetchCustomers() async {
    final rows = await _client
        .from('customer_balances')
        .select('customer_id,name,phone,balance')
        .eq('is_active', true)
        .order('name');
    return [for (final row in rows) Map<String, dynamic>.from(row as Map)];
  }
}
