import 'package:decimal/decimal.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PaymentRepository {
  const PaymentRepository(this._client);

  final SupabaseClient _client;

  Future<void> savePayment({
    required String customerId,
    required DateTime paymentDate,
    required Decimal amount,
    required String method,
    String? notes,
  }) async {
    if (amount <= Decimal.zero ||
        amount > Decimal.parse('999999999999.99') ||
        amount != amount.round(scale: 2)) {
      throw ArgumentError.value(
        amount,
        'amount',
        'Payment amount must be positive and have at most two decimal places.',
      );
    }
    final normalizedMethod = method.trim();
    if (normalizedMethod.isEmpty) {
      throw ArgumentError.value(
        method,
        'method',
        'Payment method is required.',
      );
    }

    await _client.from('payments').insert({
      'customer_id': customerId,
      'payment_date': _dateOnly(paymentDate),
      'amount': amount.toString(),
      'method': normalizedMethod,
      'notes': _optionalText(notes),
    });
  }

  String _dateOnly(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';

  String? _optionalText(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }
}
