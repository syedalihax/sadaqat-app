// ignore: deprecated_member_use
import 'package:decimal/decimal.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/payment_providers.dart';

class PaymentEntryScreen extends ConsumerStatefulWidget {
  const PaymentEntryScreen({super.key, this.customerId});

  final String? customerId;

  @override
  ConsumerState<PaymentEntryScreen> createState() => _PaymentEntryScreenState();
}

class _PaymentEntryScreenState extends ConsumerState<PaymentEntryScreen> {
  final _amount = TextEditingController();
  final _notes = TextEditingController();
  String? _customerId;
  DateTime _date = DateTime.now();
  String _method = 'cash';
  bool _loadingCustomers = true;
  List<Map<String, dynamic>> _customers = const [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _customerId = widget.customerId;
    _loadCustomers();
  }

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _loadCustomers() async {
    try {
      final customers = await ref
          .read(paymentRepositoryProvider)
          .fetchCustomers();
      if (mounted) {
        setState(() {
          _customers = customers;
          _loadingCustomers = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingCustomers = false);
    }
  }

  Future<void> _save() async {
    final amount = Decimal.tryParse(_amount.text.trim());
    if (_customerId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Customer select karein.')));
      return;
    }
    if (amount == null || amount.compareTo(Decimal.zero) <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Valid amount likhein.')));
      return;
    }

    setState(() => _saving = true);
    try {
      final id = await ref
          .read(paymentRepositoryProvider)
          .recordPayment(
            customerId: _customerId!,
            date: _date,
            amount: amount,
            method: _method,
            notes: _notes.text.trim(),
          );
      if (mounted) context.go('/payments/complete/$id');
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Payment save nahi hui.')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text('Receive Payment'),
      ),
      body: SafeArea(
        child: _loadingCustomers
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '1. Select Customer',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            initialValue: _customerId,
                            decoration: const InputDecoration(
                              hintText: 'Customer',
                              filled: true,
                              fillColor: AppColors.surface,
                            ),
                            items: [
                              for (final customer in _customers)
                                DropdownMenuItem(
                                  value: customer['customer_id'].toString(),
                                  child: Text(customer['name'].toString()),
                                ),
                            ],
                            onChanged: (value) =>
                                setState(() => _customerId = value),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            '2. Enter Amount',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _amount,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              prefixText: 'Rs. ',
                              filled: true,
                              fillColor: AppColors.surface,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            '3. Confirm',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: _date,
                                firstDate: DateTime(2027),
                                lastDate: DateTime.now().add(
                                  const Duration(days: 365),
                                ),
                              );
                              if (date != null) setState(() => _date = date);
                            },
                            icon: const Icon(Icons.calendar_today_outlined),
                            label: Text(
                              '${_date.day}/${_date.month}/${_date.year}',
                            ),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            initialValue: _method,
                            decoration: const InputDecoration(
                              labelText: 'Method',
                              filled: true,
                              fillColor: AppColors.surface,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'cash',
                                child: Text('Cash'),
                              ),
                              DropdownMenuItem(
                                value: 'bank',
                                child: Text('Bank Transfer'),
                              ),
                              DropdownMenuItem(
                                value: 'easypaisa',
                                child: Text('Easypaisa'),
                              ),
                              DropdownMenuItem(
                                value: 'jazzcash',
                                child: Text('JazzCash'),
                              ),
                            ],
                            onChanged: (value) =>
                                setState(() => _method = value ?? 'cash'),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _notes,
                            decoration: const InputDecoration(
                              labelText: 'Notes',
                              filled: true,
                              fillColor: AppColors.surface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text('Save Payment'),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
