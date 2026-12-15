// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:decimal/decimal.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/customer_providers.dart';

class CustomerListScreen extends ConsumerStatefulWidget {
  const CustomerListScreen({super.key});

  @override
  ConsumerState<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends ConsumerState<CustomerListScreen> {
  String _query = '';
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final customers = ref.watch(customerListProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(customerListProvider);
          await ref.read(customerListProvider.future);
        },
        child: SafeArea(
          child: customers.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: MediaQuery.sizeOf(context).height * 0.35),
                const Center(child: Text('Customer list load nahi hui.')),
                Center(
                  child: TextButton(
                    onPressed: () => ref.invalidate(customerListProvider),
                    child: const Text('Retry'),
                  ),
                ),
              ],
            ),
            data: (items) {
              var filtered = items.where((item) {
                final matchesQuery =
                    item.name.toLowerCase().contains(_query.toLowerCase()) ||
                    item.phone.contains(_query);
                final matchesFilter =
                    _filter == 'all' ||
                    (_filter == 'debt' &&
                        item.balance.compareTo(Decimal.zero) > 0) ||
                    (_filter == 'settled' &&
                        item.balance.compareTo(Decimal.zero) <= 0);
                return matchesQuery && matchesFilter;
              }).toList();

              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${items.length} active customers',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.inkMuted,
                              ),
                            ),
                            Text(
                              'Customer Khata',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => context.push('/customers/new'),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.charcoal,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(44, 44),
                        ),
                        icon: const Icon(Icons.person_add_alt_1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    onChanged: (value) => setState(() => _query = value),
                    decoration: const InputDecoration(
                      hintText: 'Customer ya phone search',
                      prefixIcon: Icon(Icons.search),
                      filled: true,
                      fillColor: AppColors.surfaceCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(24)),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _FilterChip(
                          label: 'All',
                          selected: _filter == 'all',
                          onTap: () => setState(() => _filter = 'all'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _FilterChip(
                          label: 'Debt',
                          selected: _filter == 'debt',
                          onTap: () => setState(() => _filter = 'debt'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _FilterChip(
                          label: 'Settled',
                          selected: _filter == 'settled',
                          onTap: () => setState(() => _filter = 'settled'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (filtered.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Text(
                        'No customers found.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.inkMuted),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1A1F2329),
                            blurRadius: 18,
                            offset: Offset(0, 8),
                            spreadRadius: -8,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          for (final customer in filtered) ...[
                            InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () =>
                                  context.push('/customers/${customer.id}'),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    _Avatar(name: customer.name),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        customer.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          'Rs. ${_format(customer.balance)}',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color:
                                                customer.balance.compareTo(
                                                      Decimal.zero,
                                                    ) >
                                                    0
                                                ? AppColors.terracotta
                                                : AppColors.tealBrand,
                                          ),
                                        ),
                                        Text(
                                          customer.balance.compareTo(
                                                    Decimal.zero,
                                                  ) >
                                                  0
                                              ? 'Outstanding'
                                              : 'Settled',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.inkMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (customer != filtered.last)
                              const Divider(height: 1),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => context.push('/customers/archive'),
                    child: const Text('View archived customers'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? AppColors.charcoal : AppColors.surfaceCard,
        foregroundColor: selected ? Colors.white : AppColors.inkMuted,
        side: BorderSide.none,
        minimumSize: const Size(0, 40),
        shape: const StadiumBorder(),
      ),
      child: Text(label),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final initials = parts.take(2).map((p) => p.isEmpty ? '' : p[0]).join();
    return CircleAvatar(
      radius: 20,
      backgroundColor: AppColors.terracotta,
      foregroundColor: Colors.white,
      child: Text(
        initials.toUpperCase(),
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
      ),
    );
  }
}

String _format(dynamic value) {
  final number = int.tryParse(value.toStringAsFixed(0)) ?? 0;
  return NumberFormat.decimalPattern('en_IN').format(number);
}
