import 'dart:async';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthRetryableFetchException, PostgrestException;

import '../../customers/data/customer_balance.dart';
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

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      await ref
          .read(paymentRepositoryProvider)
          .savePayment(
            customerId: widget.customer.id,
            paymentDate: _paymentDate,
            amount: Decimal.parse(_amountController.text.trim()),
            method: _methodController.text,
            notes: _notesController.text,
          );
      if (mounted) Navigator.of(context).pop(true);
    } on AuthRetryableFetchException {
      _showError('No internet connection. Your details are still here.');
    } on SocketException {
      _showError('No internet connection. Your details are still here.');
    } on TimeoutException {
      _showError('Saving took too long. Your details are still here.');
    } on PostgrestException {
      _showError('Could not save payment. Check the details and try again.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showError(String message) {
    if (mounted) setState(() => _errorMessage = message);
  }
}
