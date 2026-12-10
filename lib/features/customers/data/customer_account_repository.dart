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

    final deliveries = rows
        .map(CustomerAccountDelivery.fromMap)
        .toList(growable: false);
    final paymentRows = await paymentsQuery
        .order('payment_date', ascending: false)
        .order('created_at', ascending: false);
    final payments = paymentRows
        .map(CustomerPayment.fromMap)
        .toList(growable: false);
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
