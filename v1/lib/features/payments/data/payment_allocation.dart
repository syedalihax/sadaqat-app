import 'package:decimal/decimal.dart';

import '../../../core/money.dart';

class PaymentAllocationRequest {
  const PaymentAllocationRequest({
    required this.deliveryId,
    required this.amount,
  });

  final String deliveryId;
  final Decimal amount;

  Map<String, String> toMap() => {
    'delivery_id': deliveryId,
    'amount': amount.toString(),
  };

  factory PaymentAllocationRequest.fromMap(Map<String, dynamic> row) {
    final deliveryId = row['delivery_id'];
    final rawAmount = row['amount'];
    if (deliveryId is! String || deliveryId.isEmpty || rawAmount == null) {
      throw const FormatException('Invalid payment allocation request.');
    }

    final amount = parseMoney(rawAmount);
    if (amount <= Decimal.zero || amount != amount.round(scale: 2)) {
      throw const FormatException('Invalid payment allocation amount.');
    }
    return PaymentAllocationRequest(deliveryId: deliveryId, amount: amount);
  }
}

class CustomerPaymentAllocation {
  const CustomerPaymentAllocation({
    required this.id,
    required this.deliveryId,
    required this.amount,
    this.isReversed = false,
    this.reversalReason,
    this.replacementDeliveryId,
  });

  final String id;
  final String deliveryId;
  final Decimal amount;
  final bool isReversed;
  final String? reversalReason;
  final String? replacementDeliveryId;

  factory CustomerPaymentAllocation.fromMap(Map<String, dynamic> row) {
    final id = row['id'];
    final deliveryId = row['delivery_id'];
    final rawAmount = row['amount'];
    final isReversed = row['is_reversed'] ?? false;
    final reason = row['reversal_reason'];
    final replacementDeliveryId = row['replacement_delivery_id'];

    if (id is! String ||
        deliveryId is! String ||
        rawAmount == null ||
        isReversed is! bool ||
        (reason != null && reason is! String) ||
        (replacementDeliveryId != null && replacementDeliveryId is! String)) {
      throw const FormatException('Invalid payment allocation.');
    }
    final amount = parseMoney(rawAmount);
    if (amount <= Decimal.zero || amount != amount.round(scale: 2)) {
      throw const FormatException('Invalid payment allocation amount.');
    }
    if (isReversed && (reason == null || reason.trim().isEmpty)) {
      throw const FormatException('Reversed allocations need a reason.');
    }

    return CustomerPaymentAllocation(
      id: id,
      deliveryId: deliveryId,
      amount: amount,
      isReversed: isReversed,
      reversalReason: reason is String ? reason : null,
      replacementDeliveryId: replacementDeliveryId is String
          ? replacementDeliveryId
          : null,
    );
  }
}

class PaymentAllocationResult {
  const PaymentAllocationResult({
    required this.paymentId,
    required this.amount,
    required this.allocatedAmount,
    required this.unallocatedAmount,
  });

  final String paymentId;
  final Decimal amount;
  final Decimal allocatedAmount;
  final Decimal unallocatedAmount;

  factory PaymentAllocationResult.fromMap(Map<String, dynamic> row) {
    final paymentId = row['payment_id'];
    final rawAmount = row['amount'];
    final rawAllocated = row['allocated_amount'];
    final rawUnallocated = row['unallocated_amount'];
    if (paymentId is! String ||
        rawAmount == null ||
        rawAllocated == null ||
        rawUnallocated == null) {
      throw const FormatException('Invalid payment allocation result.');
    }

    final amount = parseMoney(rawAmount);
    final allocatedAmount = parseMoney(rawAllocated);
    final unallocatedAmount = parseMoney(rawUnallocated);
    if (amount <= Decimal.zero ||
        allocatedAmount < Decimal.zero ||
        unallocatedAmount < Decimal.zero ||
        allocatedAmount + unallocatedAmount != amount) {
      throw const FormatException('Inconsistent payment allocation totals.');
    }
    return PaymentAllocationResult(
      paymentId: paymentId,
      amount: amount,
      allocatedAmount: allocatedAmount,
      unallocatedAmount: unallocatedAmount,
    );
  }
}
