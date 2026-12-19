// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../providers/customer_providers.dart';

class CustomerArchiveScreen extends ConsumerWidget {
  const CustomerArchiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customers = ref.watch(archivedCustomerListProvider);
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text('Archived Customers'),
      ),
      body: customers.when(
        loading: () => SkeletonLoading(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: SkeletonList(itemCount: 6),
          ),
        ),
        error: (error, stackTrace) =>
            const Center(child: Text('Archived customers load nahi hue.')),
        data: (items) => items.isEmpty
            ? const Center(child: Text('No archived customers.'))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final customer = items[index];
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                customer.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                ),
                              ),
                              if (customer.phone.isNotEmpty)
                                Text(
                                  customer.phone,
                                  style: const TextStyle(
                                    color: AppColors.inkMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            await ref
                                .read(customerRepositoryProvider)
                                .restoreCustomer(customer.id);
                            ref.invalidate(archivedCustomerListProvider);
                            ref.invalidate(customerListProvider);
                          },
                          child: const Text('Restore'),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
