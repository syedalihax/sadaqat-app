import 'package:decimal/decimal.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class CashAccount {
  const CashAccount({
    required this.id,
    required this.name,
    required this.balance,
  });
  final String id;
  final String name;
  final Decimal balance;
}

class CashRepository {
  CashRepository(this._client);
  final SupabaseClient _client;

  Future<List<CashAccount>> fetchAccounts() async {
    final rows = await _client
        .from('cash_account_balances')
        .select('id,name,balance');
    return [
      for (final row in rows)
        CashAccount(
          id: row['id'].toString(),
          name: row['name'].toString(),
          balance: Decimal.tryParse(row['balance'].toString()) ?? Decimal.zero,
        ),
    ];
  }

  Future<String> transfer({
    required String fromId,
    required String toId,
    required Decimal amount,
    required String notes,
  }) async {
    final id = const Uuid().v4();
    await _client.rpc(
      'transfer_cash',
      params: {
        'p_transfer_id': id,
        'p_from_account_id': fromId,
        'p_to_account_id': toId,
        'p_amount': amount.toString(),
        'p_notes': notes,
      },
    );
    return id;
  }
}
