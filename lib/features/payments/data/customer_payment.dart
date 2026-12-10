import 'package:decimal/decimal.dart';

import '../../../core/money.dart';
import 'payment_allocation.dart';

class CustomerPayment {
  const CustomerPayment({
    required this.id,
    required this.paymentDate,
    required this.amount,
    required this.method,
    this.notes,
    this.allocations = const [],
    Decimal? unallocatedAmount,
  }) : unallocatedAmount = unallocatedAmount ?? amount;

  final String id;
  final DateTime paymentDate;
  final Decimal amount;
  final String method;
  final String? notes;
  final List<CustomerPaymentAllocation> allocations;
  final Decimal unallocatedAmount;

  Decimal get allocatedAmount => allocations
      .where((allocation) => !allocation.isReversed)
      .fold(Decimal.zero, (total, allocation) => total + allocation.amount);

  factory CustomerPayment.fromMap(Map<String, dynamic> row) {
    final id = row['id'];
    final paymentDate = row['payment_date'];
    final amount = row['amount'];
    final method = row['method'];
    final notes = row['notes'];
    final rawAllocations = row['allocations'];
    final rawUnallocatedAmount = row['unallocated_amount'];

    if (id is! String ||
        paymentDate is! String ||
        amount == null ||
        method is! String ||
        method.trim().isEmpty ||
        (notes != null && notes is! String) ||
        (rawAllocations != null && rawAllocations is! List)) {
      throw const FormatException('Invalid customer payment row.');
    }

    final parsedAllocations = <CustomerPaymentAllocation>[];
    if (rawAllocations is List) {
      for (final allocation in rawAllocations) {
        if (allocation is! Map) {
          throw const FormatException('Invalid customer payment allocations.');
        }
        parsedAllocations.add(
          CustomerPaymentAllocation.fromMap(
            Map<String, dynamic>.from(allocation),
          ),
        );
      }
    }
    final parsedAmount = parseMoney(amount);
    final allocatedAmount = parsedAllocations
        .where((allocation) => !allocation.isReversed)
        .fold(Decimal.zero, (total, allocation) => total + allocation.amount);
    final unallocatedAmount = rawUnallocatedAmount == null
        ? parsedAmount - allocatedAmount
        : parseMoney(rawUnallocatedAmount);
    if (allocatedAmount > parsedAmount ||
        unallocatedAmount < Decimal.zero ||
        allocatedAmount + unallocatedAmount != parsedAmount) {
      throw const FormatException('Inconsistent customer payment allocations.');
    }

    return CustomerPayment(
      id: id,
      paymentDate: DateTime.parse(paymentDate),
      amount: parsedAmount,
      method: method,
      notes: notes,
      allocations: List.unmodifiable(parsedAllocations),
      unallocatedAmount: unallocatedAmount,
    );
  }
}
