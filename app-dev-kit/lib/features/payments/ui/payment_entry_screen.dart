// ignore: deprecated_member_use
import 'package:decimal/decimal.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../../../core/utils/business_dates.dart';
import '../../../../core/widgets/app_notification.dart';
import '../data/payment_repository.dart';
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
  String? _cashAccountId;
  DateTime _date = businessToday;
  String _method = 'cash';
  bool _loadingCustomers = true;
  List<Map<String, dynamic>> _customers = const [];
  List<PaymentCashAccount> _cashAccounts = const [];
  String? _loadError;
  bool _saving = false;

  String? get _businessCashAccountId {
    for (final account in _cashAccounts) {
      if (account.name == 'Business/Owner') return account.id;
    }
    return null;
  }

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
      final cashAccounts = await ref
          .read(paymentRepositoryProvider)
          .fetchCashAccounts();
      if (mounted) {
        setState(() {
          _customers = customers;
          _cashAccounts = cashAccounts;
          _cashAccountId ??= _businessCashAccountId;
          _loadingCustomers = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadingCustomers = false;
          _loadError = 'Payment options load nahi huay.';
        });
      }
    }
  }

  Future<void> _save() async {
    final amount = Decimal.tryParse(_amount.text.trim());
    if (_customerId == null) {
      AppNotification.show(
        context,
        'Customer select karein.',
        type: AppNotificationType.warning,
      );
      return;
    }
    if (amount == null || amount.compareTo(Decimal.zero) <= 0) {
      AppNotification.show(
        context,
        'Valid amount likhein.',
        type: AppNotificationType.warning,
      );
      return;
    }
    if (_method == 'cash' && _cashAccountId == null) {
      AppNotification.show(
        context,
        'Cash kis ke paas hai select karein.',
        type: AppNotificationType.warning,
      );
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
            cashAccountId: _method == 'cash' ? _cashAccountId : null,
            notes: _notes.text.trim(),
          );
      if (mounted) context.go('/payments/complete/$id');
    } catch (_) {
      if (!mounted) return;
      AppNotification.show(
        context,
        'Payment save nahi hui.',
        type: AppNotificationType.error,
      );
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
            ? SkeletonLoading(
                child: ListView(
                  padding: EdgeInsets.all(16),
                  physics: NeverScrollableScrollPhysics(),
                  children: [
                    SkeletonCard(height: 54, radius: 16),
                    SizedBox(height: 12),
                    SkeletonList(itemCount: 6),
                  ],
                ),
              )
            : _loadError != null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_loadError!),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _loadingCustomers = true;
                          _loadError = null;
                        });
                        _loadCustomers();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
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
                                firstDate: earliestBusinessDate,
                                lastDate: businessDatePickerLastDate(
                                  futureWindow: const Duration(days: 365),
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
                            onChanged: (value) => setState(() {
                              _method = value ?? 'cash';
                              if (_method != 'cash') {
                                _cashAccountId = null;
                              } else {
                                _cashAccountId ??= _businessCashAccountId;
                              }
                            }),
                          ),
                          if (_method == 'cash') ...[
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              initialValue: _cashAccountId,
                              decoration: const InputDecoration(
                                labelText: 'Cash received by',
                                filled: true,
                                fillColor: AppColors.surface,
                              ),
                              items: [
                                for (final account in _cashAccounts)
                                  DropdownMenuItem(
                                    value: account.id,
                                    child: Text(account.name),
                                  ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _cashAccountId = value),
                            ),
                          ],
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
