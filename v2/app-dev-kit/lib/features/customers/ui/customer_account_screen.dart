// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/customer_providers.dart';

class CustomerAccountScreen extends ConsumerWidget {
  const CustomerAccountScreen({super.key, required this.customerId});

  final String customerId;

  Future<void> _archive(
    BuildContext context,
    WidgetRef ref,
    String name,
  ) async {
    final controller = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Archive customer?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Type "$name" to confirm.'),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Customer name'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(context, controller.text.trim() == name),
            child: const Text('Archive'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (confirmed != true) return;
    await ref.read(customerRepositoryProvider).archiveCustomer(customerId);
    ref.invalidate(customerListProvider);
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customer = ref.watch(customerProvider(customerId));
    final entries = ref.watch(customerEntriesProvider(customerId));

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: customer.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            const Center(child: Text('Customer account load nahi hua.')),
        data: (item) {
          if (item == null) {
            return const Center(child: Text('Customer not found.'));
          }
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Edit',
                      onPressed: () =>
                          context.push('/customers/$customerId/edit'),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: 'Archive',
                      onPressed: () => _archive(context, ref, item.name),
                      icon: const Icon(Icons.archive_outlined),
                    ),
                  ],
                ),
                Text(item.name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.terracotta,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Outstanding balance',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Rs. ${_format(item.balance)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _MiniTotal(
                              label: 'Billed',
                              value: item.totalBilled,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MiniTotal(
                              label: 'Paid',
                              value: item.totalPaid,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => context.push(
                          '/payments/new?customerId=$customerId',
                        ),
                        icon: const Icon(Icons.payments_outlined),
                        label: const Text('Receive Payment'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => context.push('/bills/$customerId'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.amberDark,
                        ),
                        icon: const Icon(Icons.receipt_long_outlined),
                        label: const Text('Create Bill'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Account History',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                entries.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, stackTrace) =>
                      const Text('Account history load nahi hui.'),
                  data: (items) => items.isEmpty
                      ? Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            'No deliveries or payments.',
                            textAlign: TextAlign.center,
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            children: [
                              for (final entry in items) ...[
                                ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: entry.isPayment
                                        ? AppColors.tealClay
                                        : AppColors.terracottaClay,
                                    foregroundColor: entry.isPayment
                                        ? AppColors.tealBrand
                                        : AppColors.terracotta,
                                    child: Icon(
                                      entry.isPayment
                                          ? Icons.payments_outlined
                                          : Icons.local_shipping_outlined,
                                    ),
                                  ),
                                  title: Text(
                                    entry.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                    ),
                                  ),
                                  subtitle: Text(entry.subtitle),
                                  trailing: Text(
                                    '${entry.isPayment ? '+' : ''} Rs. ${_format(entry.amount)}',
                                    style: TextStyle(
                                      color: entry.isPayment
                                          ? AppColors.tealBrand
                                          : AppColors.ink,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                if (entry != items.last)
                                  const Divider(height: 1),
                              ],
                            ],
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MiniTotal extends StatelessWidget {
  const _MiniTotal({required this.label, required this.value});

  final String label;
  final dynamic value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x33000000),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
          Text(
            'Rs. ${_format(value)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

String _format(dynamic value) {
  final number = int.tryParse(value.toStringAsFixed(0)) ?? 0;
  return NumberFormat.decimalPattern('en_IN').format(number);
}
