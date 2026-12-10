import 'dart:async';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthRetryableFetchException, PostgrestException;

import '../../../core/money.dart';
import '../../../core/uuid.dart';
import '../../deliveries/providers/delivery_providers.dart';
import '../../payments/data/customer_payment.dart';
import '../../payments/data/payment_allocation.dart';
import '../../payments/providers/payment_providers.dart';
import '../data/customer_account.dart';
import '../data/customer_balance.dart';
import '../providers/customer_account_providers.dart';
import '../providers/customer_providers.dart';

class CustomerAccountScreen extends ConsumerStatefulWidget {
  const CustomerAccountScreen({
    super.key,
    required this.customer,
    required this.onEditDelivery,
    required this.onAddPayment,
    required this.onCreateBill,
  });

  final CustomerBalance customer;
  final Future<bool?> Function(
    CustomerBalance customer,
    CustomerAccountDelivery delivery,
  )
  onEditDelivery;
  final Future<bool?> Function(CustomerBalance customer) onAddPayment;
  final Future<void> Function(
    CustomerAccount account,
    CustomerAccountDateRange? dateRange,
  )
  onCreateBill;

  @override
  ConsumerState<CustomerAccountScreen> createState() =>
      _CustomerAccountScreenState();
}

class _CustomerAccountScreenState extends ConsumerState<CustomerAccountScreen> {
  bool _isUpdatingDelivery = false;
  bool _isUpdatingPaymentAllocation = false;
  bool _showRemovedDeliveries = false;
  String? _deleteError;
  DateTimeRange? _dateRange;

  @override
  Widget build(BuildContext context) {
    final selectedRange = _dateRange;
    final account = selectedRange == null
        ? ref.watch(customerAccountProvider(widget.customer.id))
        : ref.watch(
            customerAccountDateRangeProvider(
              CustomerAccountDateRange(
                customerId: widget.customer.id,
                startDate: selectedRange.start,
                endDate: selectedRange.end,
              ),
            ),
          );
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.customer.name),
        actions: [
          account.when(
            data: (value) => TextButton.icon(
              key: const Key('createBillButton'),
              onPressed: () => _createBill(value),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('Bill PDF'),
            ),
            loading: () => const SizedBox.shrink(),
            error: (error, stackTrace) => const SizedBox.shrink(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addPaymentButton'),
        onPressed: _addPayment,
        icon: const Icon(Icons.payments_outlined),
        label: const Text('Add payment'),
      ),
      body: account.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        skipLoadingOnRefresh: false,
        error: (error, stackTrace) => _loadError(),
        data: _buildAccount,
      ),
    );
  }

  Widget _loadError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Could not load this customer account. Check your internet and try again.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                ref.invalidate(customerAccountProvider(widget.customer.id));
              },
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccount(CustomerAccount account) {
    return Column(
      children: [
        _buildDateRangeControls(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AccountTotal(
                    label: 'Total billed',
                    amount: account.totalBilled,
                  ),
                  const SizedBox(height: 12),
                  _AccountTotal(label: 'Total paid', amount: account.totalPaid),
                  const Divider(height: 24),
                  _AccountTotal(
                    label: 'Balance',
                    amount: account.balance,
                    emphasized: true,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_deleteError != null) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                _deleteError!,
                key: const Key('deleteDeliveryError'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
        ],
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            children: [
              Text('Payments', style: Theme.of(context).textTheme.titleLarge),
              if (account.payments.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('No payments recorded for this customer yet.'),
                )
              else
                ...account.payments.map(
                  (payment) => _PaymentCard(
                    payment,
                    deliveries: account.deliveries,
                    isBusy: _isUpdatingPaymentAllocation,
                    onCorrectAllocation: (allocation) =>
                        _correctPaymentAllocation(allocation),
                  ),
                ),
              const SizedBox(height: 12),
              Text('Deliveries', style: Theme.of(context).textTheme.titleLarge),
              if (account.deliveries.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('No deliveries for this customer yet.'),
                )
              else
                ...account.deliveries.map(
                  (delivery) => _DeliveryCard(
                    delivery: delivery,
                    isBusy: _isUpdatingDelivery,
                    onEdit: () => _editDelivery(delivery),
                    onDelete: () => _deleteDelivery(delivery),
                  ),
                ),
              const SizedBox(height: 12),
              TextButton.icon(
                key: const Key('toggleRemovedDeliveriesButton'),
                onPressed: () {
                  setState(() {
                    _showRemovedDeliveries = !_showRemovedDeliveries;
                  });
                  if (_showRemovedDeliveries) {
                    ref.invalidate(
                      removedCustomerDeliveriesProvider(widget.customer.id),
                    );
                  }
                },
                icon: Icon(
                  _showRemovedDeliveries
                      ? Icons.expand_less
                      : Icons.restore_from_trash_outlined,
                ),
                label: Text(
                  _showRemovedDeliveries
                      ? 'Hide removed deliveries'
                      : 'Removed deliveries',
                ),
              ),
              if (_showRemovedDeliveries) _buildRemovedDeliveries(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRemovedDeliveries() {
    final provider = removedCustomerDeliveriesProvider(widget.customer.id);
    return ref
        .watch(provider)
        .when(
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, stackTrace) => Column(
            children: [
              const Text(
                'Could not load removed deliveries. Check your internet.',
              ),
              TextButton(
                key: const Key('retryRemovedDeliveriesButton'),
                onPressed: () => ref.invalidate(provider),
                child: const Text('Try again'),
              ),
            ],
          ),
          data: (deliveries) {
            if (deliveries.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No removed deliveries.'),
              );
            }
            return Column(
              children: deliveries
                  .map(
                    (delivery) => _RemovedDeliveryCard(
                      delivery: delivery,
                      isBusy: _isUpdatingDelivery,
                      onRestore: () => _restoreDelivery(delivery),
                    ),
                  )
                  .toList(growable: false),
            );
          },
        );
  }

  Widget _buildDateRangeControls() {
    final range = _dateRange;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              key: const Key('accountDateRangeButton'),
              onPressed: _selectDateRange,
              icon: const Icon(Icons.date_range),
              label: Text(
                range == null
                    ? 'All dates · Filter'
                    : '${DateFormat('dd/MM/yyyy').format(range.start)}'
                          ' - ${DateFormat('dd/MM/yyyy').format(range.end)}',
              ),
            ),
          ),
          if (range != null)
            TextButton(
              key: const Key('clearAccountDateRangeButton'),
              onPressed: () => setState(() => _dateRange = null),
              child: const Text('Clear'),
            ),
        ],
      ),
    );
  }

  Future<void> _selectDateRange() async {
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      initialDateRange: _dateRange,
    );
    if (selected != null && mounted) {
      setState(() => _dateRange = selected);
    }
  }

  Future<void> _createBill(CustomerAccount account) {
    final range = _dateRange;
    return widget.onCreateBill(
      account,
      range == null
          ? null
          : CustomerAccountDateRange(
              customerId: widget.customer.id,
              startDate: range.start,
              endDate: range.end,
            ),
    );
  }

  Future<void> _addPayment() async {
    final saved = await widget.onAddPayment(widget.customer);
    if (saved == true && mounted) {
      ref.invalidate(customerAccountProvider(widget.customer.id));
      ref.invalidate(customerAccountDateRangeProvider);
      await ref.read(customerListSnapshotProvider.notifier).refresh();
    }
  }

  Future<void> _editDelivery(CustomerAccountDelivery delivery) async {
    final updated = await widget.onEditDelivery(widget.customer, delivery);
    if (updated == true && mounted) {
      ref.invalidate(customerAccountProvider(widget.customer.id));
      ref.invalidate(customerAccountDateRangeProvider);
      await ref.read(customerListSnapshotProvider.notifier).refresh();
    }
  }

  Future<void> _deleteDelivery(CustomerAccountDelivery delivery) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove this delivery?'),
        content: const Text(
          'It will no longer appear in this account. You can restore it later from Removed deliveries.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirmDeleteDeliveryButton'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _isUpdatingDelivery = true;
      _deleteError = null;
    });
    try {
      await ref
          .read(deliveryRepositoryProvider)
          .softDeleteDelivery(delivery.id);
      ref.invalidate(customerAccountProvider(widget.customer.id));
      ref.invalidate(customerAccountDateRangeProvider);
      ref.invalidate(removedCustomerDeliveriesProvider(widget.customer.id));
      await ref.read(customerListSnapshotProvider.notifier).refresh();
    } on AuthRetryableFetchException {
      _showDeleteError('No internet connection. Try again.');
    } on SocketException {
      _showDeleteError('No internet connection. Try again.');
    } on TimeoutException {
      _showDeleteError('Removing the delivery took too long. Try again.');
    } on PostgrestException {
      _showDeleteError(
        'Could not remove delivery. Check your internet and try again.',
      );
    } finally {
      if (mounted) setState(() => _isUpdatingDelivery = false);
    }
  }

  Future<void> _restoreDelivery(CustomerAccountDelivery delivery) async {
    setState(() {
      _isUpdatingDelivery = true;
      _deleteError = null;
    });
    try {
      await ref.read(deliveryRepositoryProvider).restoreDelivery(delivery.id);
      ref.invalidate(customerAccountProvider(widget.customer.id));
      ref.invalidate(customerAccountDateRangeProvider);
      ref.invalidate(removedCustomerDeliveriesProvider(widget.customer.id));
      await ref.read(customerListSnapshotProvider.notifier).refresh();
    } on AuthRetryableFetchException {
      _showDeleteError('No internet connection. Try again.');
    } on SocketException {
      _showDeleteError('No internet connection. Try again.');
    } on TimeoutException {
      _showDeleteError('Restoring the delivery took too long. Try again.');
    } on PostgrestException {
      _showDeleteError(
        'Could not restore delivery. Check your internet and try again.',
      );
    } finally {
      if (mounted) setState(() => _isUpdatingDelivery = false);
    }
  }

  Future<void> _correctPaymentAllocation(
    CustomerPaymentAllocation allocation,
  ) async {
    if (_isUpdatingPaymentAllocation) return;
    setState(() => _isUpdatingPaymentAllocation = true);
    try {
      final account = await ref
          .read(customerAccountProvider(widget.customer.id).future);
      if (!mounted) return;
      final candidates = account.deliveries
          .where(
            (delivery) =>
                delivery.id != allocation.deliveryId &&
                delivery.outstandingAmount != null &&
                delivery.outstandingAmount! >= allocation.amount,
          )
          .toList(growable: false);
      if (candidates.isEmpty) {
        _showAllocationMessage(
          'No other delivery has enough outstanding for this allocation.',
        );
        return;
      }

      final correction = await showDialog<_PaymentAllocationCorrection>(
        context: context,
        builder: (context) => _PaymentAllocationCorrectionDialog(
          allocation: allocation,
          deliveries: candidates,
        ),
      );
      if (correction == null || !mounted) return;

      await ref.read(paymentRepositoryProvider).replaceAllocation(
        reversalId: newUuidV4(),
        allocationId: allocation.id,
        replacementDeliveryId: correction.deliveryId,
        reason: correction.reason,
      );
      ref.invalidate(customerAccountProvider(widget.customer.id));
      ref.invalidate(customerAccountDateRangeProvider);
    } on AuthRetryableFetchException {
      _showAllocationMessage('No internet connection. Try again.');
    } on SocketException {
      _showAllocationMessage('No internet connection. Try again.');
    } on TimeoutException {
      _showAllocationMessage('Correction took too long. Try again.');
    } on PostgrestException {
      _showAllocationMessage(
        'Could not correct this allocation. Check the details and try again.',
      );
    } on FormatException {
      _showAllocationMessage(
        'Could not read the saved correction. Refresh the account and check it.',
      );
    } finally {
      if (mounted) setState(() => _isUpdatingPaymentAllocation = false);
    }
  }

  void _showAllocationMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _showDeleteError(String message) {
    if (mounted) setState(() => _deleteError = message);
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard(
    this.payment, {
    required this.deliveries,
    required this.isBusy,
    required this.onCorrectAllocation,
  });

  final CustomerPayment payment;
  final List<CustomerAccountDelivery> deliveries;
  final bool isBusy;
  final ValueChanged<CustomerPaymentAllocation> onCorrectAllocation;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(formatMoney(payment.amount)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                DateFormat('dd/MM/yyyy').format(payment.paymentDate),
                payment.method,
                if (payment.notes != null) payment.notes!,
              ].join(' • '),
            ),
            for (final allocation in payment.allocations)
              _buildAllocation(allocation),
            if (payment.unallocatedAmount > Decimal.zero)
              Text(
                'Unallocated: ${formatMoney(payment.unallocatedAmount)}',
                key: Key('unallocatedPayment-${payment.id}'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAllocation(CustomerPaymentAllocation allocation) {
    final deliveryLabel = _deliveryLabel(allocation.deliveryId);
    if (allocation.isReversed) {
      final replacementLabel = allocation.replacementDeliveryId == null
          ? 'replacement'
          : _deliveryLabel(allocation.replacementDeliveryId!);
      return Text(
        'Reversed ${formatMoney(allocation.amount)} from $deliveryLabel. '
        '${allocation.reversalReason} · Replaced with $replacementLabel.',
        key: Key('reversedPaymentAllocation-${allocation.id}'),
      );
    }
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        Text(
          'Allocated ${formatMoney(allocation.amount)} to $deliveryLabel',
          key: Key('paymentAllocation-${allocation.id}'),
        ),
        TextButton(
          key: Key('correctPaymentAllocation-${allocation.id}'),
          onPressed: isBusy ? null : () => onCorrectAllocation(allocation),
          child: const Text('Correct'),
        ),
      ],
    );
  }

  String _deliveryLabel(String deliveryId) {
    for (final delivery in deliveries) {
      if (delivery.id == deliveryId) {
        return '${delivery.itemName} · '
            '${DateFormat('dd/MM/yyyy').format(delivery.deliveryDate)}';
      }
    }
    return 'removed delivery';
  }
}

class _PaymentAllocationCorrection {
  const _PaymentAllocationCorrection(this.deliveryId, this.reason);

  final String deliveryId;
  final String reason;
}

class _PaymentAllocationCorrectionDialog extends StatefulWidget {
  const _PaymentAllocationCorrectionDialog({
    required this.allocation,
    required this.deliveries,
  });

  final CustomerPaymentAllocation allocation;
  final List<CustomerAccountDelivery> deliveries;

  @override
  State<_PaymentAllocationCorrectionDialog> createState() =>
      _PaymentAllocationCorrectionDialogState();
}

class _PaymentAllocationCorrectionDialogState
    extends State<_PaymentAllocationCorrectionDialog> {
  late String _deliveryId = widget.deliveries.first.id;
  final _reasonController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Correct payment allocation'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Move ${formatMoney(widget.allocation.amount)} to another delivery. '
            'The original allocation will remain in the history.',
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            key: const Key('allocationReplacementDeliveryDropdown'),
              initialValue: _deliveryId,
            decoration: const InputDecoration(
              labelText: 'Replacement delivery',
              border: OutlineInputBorder(),
            ),
            items: widget.deliveries
                .map(
                  (delivery) => DropdownMenuItem(
                    value: delivery.id,
                    child: Text(
                      '${delivery.itemName} · '
                      '${DateFormat('dd/MM/yyyy').format(delivery.deliveryDate)}',
                    ),
                  ),
                )
                .toList(growable: false),
            onChanged: (value) {
              if (value != null) setState(() => _deliveryId = value);
            },
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('allocationCorrectionReasonField'),
            controller: _reasonController,
            decoration: const InputDecoration(
              labelText: 'Reason for correction',
              border: OutlineInputBorder(),
            ),
            maxLines: 2,
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(_errorMessage!),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('saveAllocationCorrectionButton'),
          onPressed: () {
            final reason = _reasonController.text.trim();
            if (reason.isEmpty) {
              setState(() => _errorMessage = 'Enter a correction reason.');
              return;
            }
            Navigator.of(context).pop(
              _PaymentAllocationCorrection(_deliveryId, reason),
            );
          },
          child: const Text('Save correction'),
        ),
      ],
    );
  }
}

class _AccountTotal extends StatelessWidget {
  const _AccountTotal({
    required this.label,
    required this.amount,
    this.emphasized = false,
  });

  final String label;
  final Decimal amount;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final style = emphasized
        ? Theme.of(context).textTheme.titleLarge
        : Theme.of(context).textTheme.titleMedium;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(
          formatMoney(amount),
          key: Key('account${label.replaceAll(' ', '')}'),
          style: style,
        ),
      ],
    );
  }
}

class _DeliveryCard extends StatelessWidget {
  const _DeliveryCard({
    required this.delivery,
    required this.isBusy,
    required this.onEdit,
    required this.onDelete,
  });

  final CustomerAccountDelivery delivery;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final details = <String>[
      '${delivery.loads} loads',
      '${delivery.quantity} ${delivery.unit}',
      'Rate ${formatMoney(delivery.rate)}',
      if (delivery.mark != null) 'Mark ${delivery.mark}',
      if (delivery.variant != null) delivery.variant!,
      if (delivery.vehicleName != null) delivery.vehicleName!,
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    delivery.itemName,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(DateFormat('dd/MM/yyyy').format(delivery.deliveryDate)),
              ],
            ),
            const SizedBox(height: 6),
            Text(details.join(' • ')),
            if (delivery.notes != null) ...[
              const SizedBox(height: 4),
              Text(delivery.notes!),
            ],
            const SizedBox(height: 6),
            Text(
              'Total: ${formatMoney(delivery.total)}',
              style: theme.textTheme.titleMedium,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  key: Key('editDelivery${delivery.id}'),
                  tooltip: 'Edit delivery',
                  onPressed: isBusy ? null : onEdit,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  key: Key('deleteDelivery${delivery.id}'),
                  tooltip: 'Remove delivery',
                  onPressed: isBusy ? null : onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RemovedDeliveryCard extends StatelessWidget {
  const _RemovedDeliveryCard({
    required this.delivery,
    required this.isBusy,
    required this.onRestore,
  });

  final CustomerAccountDelivery delivery;
  final bool isBusy;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(delivery.itemName),
        subtitle: Text(
          '${DateFormat('dd/MM/yyyy').format(delivery.deliveryDate)} · '
          '${delivery.loads} loads · ${formatMoney(delivery.total)}',
        ),
        trailing: IconButton(
          key: Key('restoreDelivery${delivery.id}'),
          tooltip: 'Restore delivery',
          onPressed: isBusy ? null : onRestore,
          icon: const Icon(Icons.restore),
        ),
      ),
    );
  }
}
