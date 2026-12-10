import 'package:supabase_flutter/supabase_flutter.dart';

import '../../payments/data/customer_payment.dart';
import 'customer_account.dart';

class CustomerAccountRepository {
  const CustomerAccountRepository(this._client);

  final SupabaseClient _client;

  Future<CustomerAccount> fetchAccount(
    String customerId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if ((startDate == null) != (endDate == null)) {
      throw ArgumentError('Both account date range bounds are required.');
    }
    if (startDate != null && endDate!.isBefore(startDate)) {
      throw ArgumentError('Account date range end must not be before start.');
    }

    final customerSummary = await _client
        .from('customer_balances')
        .select('customer_id,name,total_billed,total_paid,balance')
        .eq('customer_id', customerId)
        .maybeSingle();
    if (customerSummary == null) {
      throw StateError('Customer account was not found.');
    }

    var deliveriesQuery = _client
        .from('deliveries')
        .select(
          'id,delivery_date,item_id,loads,quantity,unit,rate,total,'
          'vehicle_id,mark,variant,notes,items(name),vehicles(name)',
        )
        .eq('customer_id', customerId)
        .isFilter('deleted_at', null);
    var paymentsQuery = _client
        .from('payments')
        .select('id,payment_date,amount,method,notes')
        .eq('customer_id', customerId)
        .isFilter('deleted_at', null);
    if (startDate != null && endDate != null) {
      final start = _dateOnly(startDate);
      final end = _dateOnly(endDate);
      deliveriesQuery = deliveriesQuery
          .gte('delivery_date', start)
          .lte('delivery_date', end);
      paymentsQuery = paymentsQuery
          .gte('payment_date', start)
          .lte('payment_date', end);
    }

    final rows = await deliveriesQuery
        .order('delivery_date', ascending: false)
        .order('created_at', ascending: false);

    final paymentRows = await paymentsQuery
        .order('payment_date', ascending: false)
        .order('created_at', ascending: false);
    final allocationsByPayment = await _fetchPaymentAllocations(paymentRows);
    final payments = paymentRows.map((row) {
      final paymentId = row['id'];
      if (paymentId is! String) {
        throw const FormatException('Invalid customer payment row.');
      }
      return CustomerPayment.fromMap({
        ...Map<String, dynamic>.from(row),
        'allocations': allocationsByPayment[paymentId] ?? const [],
      });
    }).toList(growable: false);
    final outstandingAmounts = await _fetchOutstandingAmounts(customerId);
    final deliveries = rows.map((row) {
      final deliveryId = row['id'];
      if (deliveryId is! String || !outstandingAmounts.containsKey(deliveryId)) {
        throw const FormatException('Invalid delivery outstanding amounts.');
      }
      return CustomerAccountDelivery.fromMap({
        ...Map<String, dynamic>.from(row),
        'outstanding_amount': outstandingAmounts[deliveryId],
      });
    }).toList(growable: false);
    final summary = startDate == null
        ? customerSummary
        : await _fetchDateRangeSummary(
            customerSummary,
            customerId,
            startDate,
            endDate!,
          );
    return CustomerAccount.fromMap(summary, deliveries, payments: payments);
  }

  Future<List<CustomerAccountDelivery>> fetchRemovedDeliveries(
    String customerId,
  ) async {
    final rows = await _client
        .from('deliveries')
        .select(
          'id,delivery_date,item_id,loads,quantity,unit,rate,total,'
          'vehicle_id,mark,variant,notes,items(name),vehicles(name)',
        )
        .eq('customer_id', customerId)
        .not('deleted_at', 'is', null)
        .order('delivery_date', ascending: false)
        .order('created_at', ascending: false);
    return rows.map(CustomerAccountDelivery.fromMap).toList(growable: false);
  }

  Future<Map<String, List<Map<String, dynamic>>>> _fetchPaymentAllocations(
    List<Map<String, dynamic>> paymentRows,
  ) async {
    if (paymentRows.isEmpty) return const {};
    final paymentIds = paymentRows
        .map((row) => row['id'])
        .whereType<String>()
        .toList(growable: false);
    if (paymentIds.isEmpty) return const {};

    final allocationRows = await _client
        .from('payment_allocations')
        .select('id,payment_id,delivery_id,amount')
        .inFilter('payment_id', paymentIds);
    if (allocationRows.isEmpty) return const {};
    final allocationIds = allocationRows
        .map((row) => row['id'])
        .whereType<String>()
        .toList(growable: false);
    final reversalRows = allocationIds.isEmpty
        ? const <Map<String, dynamic>>[]
        : await _client
              .from('payment_allocation_reversals')
              .select('allocation_id,reason,replacement_allocation_id')
              .inFilter('allocation_id', allocationIds);

    final allocationRowsById = <String, Map<String, dynamic>>{
      for (final row in allocationRows)
        if (row['id'] is String) row['id'] as String: row,
    };
    final reversalsByAllocation = <String, Map<String, dynamic>>{
      for (final row in reversalRows)
        if (row['allocation_id'] is String)
          row['allocation_id'] as String: row,
    };
    final allocationsByPayment = <String, List<Map<String, dynamic>>>{};
    for (final row in allocationRows) {
      final paymentId = row['payment_id'];
      final allocationId = row['id'];
      final deliveryId = row['delivery_id'];
      if (paymentId is! String ||
          allocationId is! String ||
          deliveryId is! String ||
          row['amount'] == null) {
        throw const FormatException('Invalid payment allocation row.');
      }
      final reversal = reversalsByAllocation[allocationId];
      final replacementAllocationId = reversal?['replacement_allocation_id'];
      final replacementRow = replacementAllocationId is String
          ? allocationRowsById[replacementAllocationId]
          : null;
      final replacementDeliveryId = replacementRow == null
          ? null
          : replacementRow['delivery_id'];
      (allocationsByPayment[paymentId] ??= []).add({
        'id': allocationId,
        'delivery_id': deliveryId,
        'amount': row['amount'],
        'is_reversed': reversal != null,
        'reversal_reason': reversal?['reason'],
        'replacement_delivery_id': replacementDeliveryId,
      });
    }
    return allocationsByPayment;
  }

  Future<Map<String, String>> _fetchOutstandingAmounts(
    String customerId,
  ) async {
    final rows = await _client.rpc(
      'customer_delivery_outstanding_balances',
      params: {'p_customer_id': customerId},
    );
    if (rows is! List) {
      throw const FormatException('Invalid delivery outstanding amounts.');
    }
    final amounts = <String, String>{};
    for (final row in rows) {
      if (row is! Map ||
          row['delivery_id'] is! String ||
          row['outstanding_amount'] is! String) {
        throw const FormatException('Invalid delivery outstanding amounts.');
      }
      amounts[row['delivery_id'] as String] =
          row['outstanding_amount'] as String;
    }
    return amounts;
  }

  Future<Map<String, dynamic>> _fetchDateRangeSummary(
    Map<String, dynamic> customerSummary,
    String customerId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final result = await _client.rpc(
      'customer_account_totals_for_date_range',
      params: {
        'p_customer_id': customerId,
        'p_start_date': _dateOnly(startDate),
        'p_end_date': _dateOnly(endDate),
      },
    );
    if (result is! List || result.length != 1 || result.single is! Map) {
      throw const FormatException(
        'Supabase returned invalid date range totals.',
      );
    }
    return Map<String, dynamic>.from(customerSummary)
      ..addAll(Map<String, dynamic>.from(result.single as Map));
  }

  String _dateOnly(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}
