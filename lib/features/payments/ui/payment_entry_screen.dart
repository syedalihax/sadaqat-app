import 'dart:async';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthRetryableFetchException, PostgrestException;

import '../../../core/money.dart';
import '../../../core/uuid.dart';
import '../../customers/data/customer_account.dart';
import '../../customers/data/customer_balance.dart';
import '../../customers/providers/customer_account_providers.dart';
import '../../offline_queue/data/pending_entry.dart';
import '../../offline_queue/providers/pending_entry_providers.dart';
import '../data/payment_allocation.dart';
import '../providers/payment_providers.dart';

class PaymentEntryScreen extends ConsumerStatefulWidget {
  const PaymentEntryScreen({super.key, required this.customer});

  final CustomerBalance customer;

  @override
  ConsumerState<PaymentEntryScreen> createState() => _PaymentEntryScreenState();
}

class _PaymentEntryScreenState extends ConsumerState<PaymentEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _methodController = TextEditingController(text: 'Cash');
  final _notesController = TextEditingController();
  final Map<String, TextEditingController> _allocationControllers = {};
  DateTime _paymentDate = DateTime.now();
  bool _isSaving = false;
  bool _manualAllocation = false;
  String? _errorMessage;

  @override
  void dispose() {
    _amountController.dispose();
    _methodController.dispose();
    _notesController.dispose();
    for (final controller in _allocationControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final account = _manualAllocation
        ? ref.watch(customerAccountProvider(widget.customer.id))
        : null;
    return Scaffold(
      appBar: AppBar(title: Text('Add payment · ${widget.customer.name}')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('paymentAmountField'),
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Amount (Rs.)',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: _validateAmount,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              key: const Key('paymentDateButton'),
              onPressed: _isSaving ? null : _selectDate,
              child: Text(DateFormat('dd/MM/yyyy').format(_paymentDate)),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('paymentMethodField'),
              controller: _methodController,
              decoration: const InputDecoration(
                labelText: 'Method',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a payment method.'
                  : null,
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('paymentNotesField'),
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              key: const Key('manualPaymentAllocationSwitch'),
              contentPadding: EdgeInsets.zero,
              value: _manualAllocation,
              onChanged: _isSaving
                  ? null
                  : (value) => setState(() {
                      _manualAllocation = value;
                      _errorMessage = null;
                    }),
              title: const Text('Choose deliveries manually'),
              subtitle: Text(
                _manualAllocation
                    ? 'Select how much goes to each delivery.'
                    : 'Payment will go to the oldest outstanding deliveries.',
              ),
            ),
            if (_manualAllocation && account != null) ...[
              const SizedBox(height: 8),
              account.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
                error: (error, stackTrace) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Could not load outstanding deliveries. Check your internet and try again.',
                    ),
                    TextButton(
                      key: const Key('retryPaymentAllocationsButton'),
                      onPressed: () => ref.invalidate(
                        customerAccountProvider(widget.customer.id),
                      ),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
                data: _buildManualAllocationFields,
              ),
            ],
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                key: const Key('paymentSaveError'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('savePaymentButton'),
              onPressed: _isSaving ||
                      (_manualAllocation && !(account?.hasValue ?? false))
                  ? null
                  : _save,
              child: _isSaving
                  ? const CircularProgressIndicator()
                  : const Text('Save payment'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManualAllocationFields(CustomerAccount account) {
    final outstandingDeliveries = account.deliveries
        .where(
          (delivery) =>
              delivery.outstandingAmount != null &&
              delivery.outstandingAmount! > Decimal.zero,
        )
        .toList(growable: false);
    if (outstandingDeliveries.isEmpty) {
      return const Text(
        'No outstanding deliveries. The payment will remain unallocated.',
      );
    }

    return Column(
      children: outstandingDeliveries.map((delivery) {
        final controller = _allocationControllers.putIfAbsent(
          delivery.id,
          TextEditingController.new,
        );
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextFormField(
            key: Key('paymentAllocation-${delivery.id}'),
            controller: controller,
            enabled: !_isSaving,
            decoration: InputDecoration(
              labelText: 'Allocate to ${delivery.itemName}',
              helperText:
                  '${DateFormat('dd/MM/yyyy').format(delivery.deliveryDate)} · '
                  'Outstanding: ${formatMoney(delivery.outstandingAmount!)}',
              border: const OutlineInputBorder(),
            ),
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
          ),
        );
      }).toList(growable: false),
    );
  }

  String? _validateAmount(String? value) {
    final text = value?.trim() ?? '';
    if (!RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(text)) {
      return 'Enter a valid amount with up to 2 decimal places.';
    }
    final amount = Decimal.parse(text);
    if (amount <= Decimal.zero || amount > Decimal.parse('999999999999.99')) {
      return 'Amount must be greater than zero and within the limit.';
    }
    return null;
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (selected != null && mounted) {
      setState(() => _paymentDate = selected);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final id = newUuidV4();
    final repository = ref.read(paymentRepositoryProvider);
    final amount = Decimal.parse(_amountController.text.trim());
    final method = _methodController.text.trim();
    final account = _manualAllocation
        ? ref.read(customerAccountProvider(widget.customer.id)).asData?.value
        : null;
    final allocations = _manualAllocation
        ? _validatedManualAllocations(account, amount)
        : null;
    if (_manualAllocation && allocations == null) return;
    final payload = repository.buildPaymentPayload(
      id: id,
      customerId: widget.customer.id,
      paymentDate: _paymentDate,
      amount: amount,
      method: method,
      notes: _notesController.text,
      allocations: allocations,
    );

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      final result = await repository.savePayment(
        id: id,
        customerId: widget.customer.id,
        paymentDate: _paymentDate,
        amount: amount,
        method: method,
        notes: _notesController.text,
        allocations: allocations,
      );
      if (mounted) setState(() => _isSaving = false);
      if (result.unallocatedAmount > Decimal.zero && mounted) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Payment saved'),
            content: Text(
              '${formatMoney(result.unallocatedAmount)} remains unallocated.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ],
          ),
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } on AuthRetryableFetchException {
      await _savePaymentOffline(id, payload);
    } on SocketException {
      await _savePaymentOffline(id, payload);
    } on TimeoutException {
      await _savePaymentOffline(id, payload);
    } on PostgrestException {
      _showError('Could not save payment. Check the details and try again.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  List<PaymentAllocationRequest>? _validatedManualAllocations(
    CustomerAccount? account,
    Decimal paymentAmount,
  ) {
    if (account == null) {
      _showError('Could not load outstanding deliveries. Try again.');
      return null;
    }

    final allocations = <PaymentAllocationRequest>[];
    var totalAllocated = Decimal.zero;
    for (final delivery in account.deliveries) {
      final text = _allocationControllers[delivery.id]?.text.trim() ?? '';
      if (text.isEmpty) continue;
      if (!RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(text)) {
        _showError('Enter valid allocation amounts with up to 2 decimals.');
        return null;
      }
      final allocationAmount = Decimal.parse(text);
      final available = delivery.outstandingAmount;
      if (available == null ||
          allocationAmount <= Decimal.zero ||
          allocationAmount > available) {
        _showError('An allocation exceeds that delivery outstanding amount.');
        return null;
      }
      allocations.add(
        PaymentAllocationRequest(
          deliveryId: delivery.id,
          amount: allocationAmount,
        ),
      );
      totalAllocated += allocationAmount;
    }
    if (totalAllocated > paymentAmount) {
      _showError('Allocations cannot exceed the payment amount.');
      return null;
    }
    return allocations;
  }

  Future<void> _savePaymentOffline(
    String id,
    Map<String, Object?> payload,
  ) async {
    final createdBy = ref.read(pendingEntryUserIdProvider);
    if (createdBy == null) {
      _showError('Sign in again before saving this entry offline.');
      return;
    }

    try {
      await ref
          .read(pendingEntryStorageProvider)
          .add(
            PendingEntry(
              id: id,
              type: PendingEntryType.payment,
              createdBy: createdBy,
              queuedAt: DateTime.now().toUtc(),
              payload: Map<String, dynamic>.from(payload),
            ),
          );
      ref.invalidate(pendingEntryCountProvider);
    } on PlatformException {
      _showError(
        'Could not save an offline copy. Your details are still here.',
      );
      return;
    }

    if (!mounted) return;
    setState(() => _isSaving = false);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Payment saved on this phone'),
        content: const Text(
          'It will sync when internet is back. The account balance will update '
          'after syncing.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
    if (mounted) Navigator.of(context).pop(false);
  }

  void _showError(String message) {
    if (mounted) setState(() => _errorMessage = message);
  }
}
