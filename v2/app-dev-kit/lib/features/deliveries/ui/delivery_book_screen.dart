// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/delivery_providers.dart';

class DeliveryBookScreen extends ConsumerWidget {
  const DeliveryBookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deliveries = ref.watch(deliveryListProvider);
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: deliveries.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) =>
              const Center(child: Text('Deliveries load nahi hui.')),
          data: (items) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Delivery Book',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => context.push('/deliveries/rates'),
                    icon: const Icon(Icons.sell_outlined),
                  ),
                  IconButton(
                    onPressed: () => context.push('/deliveries/new'),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.tealBrand,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (items.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'No deliveries yet.',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      for (final item in items) ...[
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.terracottaClay,
                            foregroundColor: AppColors.terracotta,
                            child: const Icon(Icons.local_shipping_outlined),
                          ),
                          title: Text(
                            item.customer,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          subtitle: Text(
                            '${item.item} · ${item.loads} load${item.loads == 1 ? '' : 's'} · ${item.date}',
                          ),
                          trailing: Text(
                            'Rs. ${NumberFormat.decimalPattern('en_IN').format(int.tryParse(item.total.toStringAsFixed(0)) ?? 0)}',
                            style: const TextStyle(
                              color: AppColors.terracotta,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          onLongPress: () async {
                            await ref
                                .read(deliveryRepositoryProvider)
                                .softDelete(item.id);
                            ref.invalidate(deliveryListProvider);
                          },
                        ),
                        if (item != items.last) const Divider(height: 1),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
