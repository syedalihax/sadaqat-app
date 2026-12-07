import 'dart:async';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthRetryableFetchException, PostgrestException;

import '../../../core/uuid.dart';
import '../../customers/data/customer_balance.dart';
import '../../offline_queue/data/pending_entry.dart';
import '../../offline_queue/providers/pending_entry_providers.dart';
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
  DateTime _paymentDate = DateTime.now();
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _amountController.dispose();
    _methodController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
              onPressed: _isSaving ? null : _save,
              child: _isSaving
                  ? const CircularProgressIndicator()
                  : const Text('Save payment'),
            ),
          ],
        ),
      ),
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
    final payload = repository.buildPaymentPayload(
      id: id,
      customerId: widget.customer.id,
      paymentDate: _paymentDate,
      amount: amount,
      method: method,
      notes: _notesController.text,
    );

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      await repository.savePayment(
        id: id,
        customerId: widget.customer.id,
        paymentDate: _paymentDate,
        amount: amount,
        method: method,
        notes: _notesController.text,
      );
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
