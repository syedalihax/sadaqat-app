import 'package:decimal/decimal.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class PaymentCashAccount {
  const PaymentCashAccount({required this.id, required this.name});

  final String id;
  final String name;
}

class PaymentReceipt {
  const PaymentReceipt({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.date,
    required this.amount,
    required this.method,
    required this.cashCustodian,
    required this.currentBalance,
    required this.notes,
    required this.archived,
  });

  final String id;
  final String customerId;
  final String customerName;
  final DateTime date;
  final Decimal amount;
  final String method;
  final String? cashCustodian;
  final Decimal? currentBalance;
  final String? notes;
  final bool archived;

  String get methodLabel => switch (method.toLowerCase()) {
    'cash' => 'Cash',
    'bank' => 'Bank Transfer',
    'easypaisa' => 'Easypaisa',
    'jazzcash' => 'JazzCash',
    _ => method,
  };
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

  Future<PaymentReceipt> fetchReceipt(String paymentId) async {
    final payment = await _client
        .from('payments')
        .select(
          'id,customer_id,payment_date,amount,method,notes,deleted_at,customers(name)',
        )
        .eq('id', paymentId)
        .maybeSingle();
    if (payment == null) {
      throw StateError('Payment $paymentId was not found.');
    }

    final customerId = payment['customer_id']?.toString();
    final customerName = _relationName(payment['customers']);
    final date = DateTime.tryParse(payment['payment_date']?.toString() ?? '');
    final amount = Decimal.tryParse(payment['amount']?.toString() ?? '');
    final method = payment['method']?.toString() ?? '';
    if (customerId == null ||
        customerName.isEmpty ||
        date == null ||
        amount == null ||
        method.isEmpty) {
      throw StateError('Payment $paymentId has incomplete receipt details.');
    }

    String? cashCustodian;
    if (method.toLowerCase() == 'cash') {
      final entries = await _client
          .from('cash_ledger_entries')
          .select(
            'cash_account_id,entry_type,amount,direction,reference_id,cash_accounts(name)',
          )
          .eq('entry_type', 'payment')
          .eq('reference_id', paymentId)
          .isFilter('deleted_at', null);
      if (entries.length != 1) {
        throw StateError(
          'Cash payment $paymentId must have exactly one cash ledger entry.',
        );
      }
      final entry = entries.single;
      final ledgerAmount = Decimal.tryParse(entry['amount']?.toString() ?? '');
      cashCustodian = _relationName(entry['cash_accounts']);
      if (entry['reference_id']?.toString() != paymentId ||
          int.tryParse(entry['direction']?.toString() ?? '') != 1 ||
          ledgerAmount != amount ||
          cashCustodian.isEmpty) {
        throw StateError('Cash payment $paymentId has inconsistent cash data.');
      }
    }

    final customerBalance = await _client
        .from('customer_balances')
        .select('balance')
        .eq('customer_id', customerId)
        .maybeSingle();
    Decimal? currentBalance;
    if (customerBalance != null) {
      currentBalance = Decimal.tryParse(
        customerBalance['balance']?.toString() ?? '',
      );
      if (currentBalance == null) {
        throw StateError('Customer balance for $customerId is invalid.');
      }
    }

    return PaymentReceipt(
      id: paymentId,
      customerId: customerId,
      customerName: customerName,
      date: date,
      amount: amount,
      method: method,
      cashCustodian: cashCustodian,
      currentBalance: currentBalance,
      notes: payment['notes']?.toString(),
      archived: payment['deleted_at'] != null,
    );
  }

  String _relationName(dynamic value) {
    if (value is Map) return value['name']?.toString() ?? '';
    if (value is List && value.isNotEmpty && value.first is Map) {
      return (value.first as Map)['name']?.toString() ?? '';
    }
    return '';
  }
}
