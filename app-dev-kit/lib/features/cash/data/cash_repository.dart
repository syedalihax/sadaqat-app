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

class CashTransferRecord {
  const CashTransferRecord({
    required this.id,
    required this.fromAccount,
    required this.toAccount,
    required this.amount,
    required this.occurredAt,
    required this.notes,
  });

  final String id;
  final String fromAccount;
  final String toAccount;
  final Decimal amount;
  final DateTime occurredAt;
  final String? notes;

  factory CashTransferRecord.fromEntries(
    String id,
    List<Map<String, dynamic>> entries,
  ) {
    if (entries.length != 2) {
      throw StateError(
        'Transfer $id does not have exactly two ledger entries.',
      );
    }
    final outgoing = entries.where(
      (row) => row['entry_type'] == 'transfer_out',
    );
    final incoming = entries.where((row) => row['entry_type'] == 'transfer_in');
    if (outgoing.length != 1 || incoming.length != 1) {
      throw StateError('Transfer $id is missing a matching in/out entry.');
    }
    final out = outgoing.single;
    final into = incoming.single;
    final outAmount = Decimal.tryParse(out['amount']?.toString() ?? '');
    final inAmount = Decimal.tryParse(into['amount']?.toString() ?? '');
    final outDate = DateTime.tryParse(out['occurred_at']?.toString() ?? '');
    final fromAccount = _accountName(out['cash_accounts']);
    final toAccount = _accountName(into['cash_accounts']);
    if (out['reference_id']?.toString() != id ||
        into['reference_id']?.toString() != id ||
        int.tryParse(out['direction']?.toString() ?? '') != -1 ||
        int.tryParse(into['direction']?.toString() ?? '') != 1 ||
        out['cash_account_id'] == into['cash_account_id'] ||
        outAmount == null ||
        inAmount == null ||
        outAmount != inAmount ||
        outDate == null ||
        fromAccount.isEmpty ||
        toAccount.isEmpty) {
      throw StateError('Transfer $id has inconsistent ledger entries.');
    }
    return CashTransferRecord(
      id: id,
      fromAccount: fromAccount,
      toAccount: toAccount,
      amount: outAmount,
      occurredAt: outDate,
      notes: out['notes']?.toString(),
    );
  }

  static String _accountName(dynamic relation) {
    if (relation is Map) return relation['name']?.toString() ?? '';
    if (relation is List && relation.isNotEmpty && relation.first is Map) {
      return (relation.first as Map)['name']?.toString() ?? '';
    }
    return '';
  }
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
          balance:
              Decimal.tryParse(row['balance'].toString()) ??
              (throw FormatException('Invalid cash balance for ${row['id']}')),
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

  Future<CashTransferRecord> fetchTransfer(String id) async {
    final rows = await _client
        .from('cash_ledger_entries')
        .select(
          'reference_id,entry_type,amount,direction,occurred_at,notes,cash_account_id,cash_accounts(name)',
        )
        .eq('reference_id', id)
        .inFilter('entry_type', ['transfer_out', 'transfer_in'])
        .isFilter('deleted_at', null);
    if (rows.isEmpty) throw StateError('Cash transfer $id was not found.');
    return CashTransferRecord.fromEntries(id, [
      for (final row in rows) Map<String, dynamic>.from(row),
    ]);
  }

  Future<List<CashTransferRecord>> fetchTransfers({
    required DateTime from,
    required DateTime through,
  }) async {
    final fromUtc = DateTime(from.year, from.month, from.day).toUtc();
    final untilUtc = DateTime(
      through.year,
      through.month,
      through.day + 1,
    ).toUtc();
    final rows = await _client
        .from('cash_ledger_entries')
        .select(
          'reference_id,entry_type,amount,direction,occurred_at,notes,cash_account_id,cash_accounts(name)',
        )
        .inFilter('entry_type', ['transfer_out', 'transfer_in'])
        .isFilter('deleted_at', null)
        .gte('occurred_at', fromUtc.toIso8601String())
        .lt('occurred_at', untilUtc.toIso8601String())
        .order('occurred_at', ascending: false);
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (final raw in rows) {
      final row = Map<String, dynamic>.from(raw);
      final id = row['reference_id']?.toString();
      if (id == null || id.isEmpty) {
        throw StateError('A cash transfer ledger entry has no reference ID.');
      }
      grouped.putIfAbsent(id, () => []).add(row);
    }
    final transfers = [
      for (final entry in grouped.entries)
        CashTransferRecord.fromEntries(entry.key, entry.value),
    ];
    transfers.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return transfers;
  }
}
