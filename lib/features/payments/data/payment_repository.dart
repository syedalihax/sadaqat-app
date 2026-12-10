import 'package:decimal/decimal.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/uuid.dart';
import 'payment_allocation.dart';

class PaymentRepository {
  const PaymentRepository(this._client);

  final SupabaseClient _client;

  Future<PaymentAllocationResult> savePayment({
    String? id,
    required String customerId,
    required DateTime paymentDate,
    required Decimal amount,
    required String method,
    String? notes,
    List<PaymentAllocationRequest>? allocations,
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

    final result = await _client.rpc(
      'record_customer_payment',
      params: {
        'p_payment_id': id ?? newUuidV4(),
        'p_customer_id': customerId,
        'p_payment_date': _dateOnly(paymentDate),
        'p_amount': amount.toString(),
        'p_method': normalizedMethod,
        'p_notes': _optionalText(notes),
        'p_manual_allocations': allocations
            ?.map((allocation) => allocation.toMap())
            .toList(growable: false),
      },
    );
    if (result is! Map) {
      throw const FormatException('Supabase returned invalid payment totals.');
    }
    return PaymentAllocationResult.fromMap(Map<String, dynamic>.from(result));
  }

  Future<PaymentAllocationResult> savePaymentFromPayload(
    Map<String, dynamic> payload,
  ) async {
    final id = payload['id'];
    final customerId = payload['customer_id'];
    final paymentDate = payload['payment_date'];
    final amount = payload['amount'];
    final method = payload['method'];
    final notes = payload['notes'];
    final rawAllocations = payload['manual_allocations'];
    if (id is! String ||
        customerId is! String ||
        paymentDate is! String ||
        amount == null ||
        method is! String ||
        (notes != null && notes is! String) ||
        (rawAllocations != null && rawAllocations is! List)) {
      throw const FormatException('Invalid saved payment entry.');
    }

    final allocations = <PaymentAllocationRequest>[];
    if (rawAllocations is List) {
      for (final rawAllocation in rawAllocations) {
        if (rawAllocation is! Map) {
          throw const FormatException('Invalid saved payment allocation.');
        }
        allocations.add(
          PaymentAllocationRequest.fromMap(
            Map<String, dynamic>.from(rawAllocation),
          ),
        );
      }
    }
    return savePayment(
      id: id,
      customerId: customerId,
      paymentDate: DateTime.parse(paymentDate),
      amount: Decimal.parse(amount.toString()),
      method: method,
      notes: notes,
      allocations: rawAllocations == null ? null : allocations,
    );
  }

  Future<PaymentAllocationResult> replaceAllocation({
    required String reversalId,
    required String allocationId,
    required String replacementDeliveryId,
    required String reason,
  }) async {
    final result = await _client.rpc(
      'replace_payment_allocation',
      params: {
        'p_reversal_id': reversalId,
        'p_allocation_id': allocationId,
        'p_replacement_delivery_id': replacementDeliveryId,
        'p_reason': reason.trim(),
      },
    );
    if (result is! Map) {
      throw const FormatException('Supabase returned invalid payment totals.');
    }
    return PaymentAllocationResult.fromMap(Map<String, dynamic>.from(result));
  }

  Map<String, Object?> buildPaymentPayload({
    required String id,
    required String customerId,
    required DateTime paymentDate,
    required Decimal amount,
    required String method,
    String? notes,
    List<PaymentAllocationRequest>? allocations,
  }) => {
    'id': id,
    'customer_id': customerId,
    'payment_date': _dateOnly(paymentDate),
    'amount': amount.toString(),
    'method': method.trim(),
    'notes': _optionalText(notes),
    'manual_allocations': allocations
        ?.map((allocation) => allocation.toMap())
        .toList(growable: false),
  };

  String _dateOnly(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';

  String? _optionalText(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }
}
