import 'package:decimal/decimal.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class PaymentCashAccount {
  const PaymentCashAccount({required this.id, required this.name});

  final String id;
  final String name;
}

class PaymentRepository {
  PaymentRepository(this._client);

  final SupabaseClient _client;

  Future<String> recordPayment({
    required String customerId,
    required DateTime date,
    required Decimal amount,
    required String method,
    required String? cashAccountId,
    required String notes,
  }) async {
    final paymentId = const Uuid().v4();
    await _client.rpc(
      'record_customer_payment_with_cash',
      params: {
        'p_payment_id': paymentId,
        'p_customer_id': customerId,
        'p_payment_date':
            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
        'p_amount': amount.toString(),
        'p_method': method,
        'p_cash_account_id': cashAccountId,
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

  Future<List<PaymentCashAccount>> fetchCashAccounts() async {
    final rows = await _client
        .from('cash_account_balances')
        .select('id,name')
        .eq('is_active', true)
        .order('name');
    return [
      for (final row in rows)
        PaymentCashAccount(
          id: row['id'].toString(),
          name: row['name'].toString(),
        ),
    ];
  }
}
