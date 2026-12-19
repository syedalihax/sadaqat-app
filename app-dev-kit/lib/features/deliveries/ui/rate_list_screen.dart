// ignore: deprecated_member_use
import 'package:decimal/decimal.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../providers/delivery_providers.dart';

class RateListScreen extends ConsumerWidget {
  const RateListScreen({super.key});

  Future<void> _editRate(
    BuildContext context,
    WidgetRef ref,
    String id,
    String label,
    Decimal rate,
  ) async {
    final controller = TextEditingController(text: rate.toString());
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(label),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Rate'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final value = Decimal.tryParse(controller.text.trim());
    controller.dispose();
    if (value == null) return;
    await ref.read(deliveryRepositoryProvider).updateRate(id, value);
    ref.invalidate(deliveryRateListProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rates = ref.watch(deliveryRateListProvider);
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text('Rate List'),
      ),
      body: rates.when(
        loading: () => SkeletonLoading(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: SkeletonList(itemCount: 8),
          ),
        ),
        error: (error, stackTrace) =>
            const Center(child: Text('Rates load nahi hui.')),
        data: (items) => items.isEmpty
            ? const Center(child: Text('No rates configured.'))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final rate = items[index];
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
                                rate.itemName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                ),
                              ),
                              Text(
                                rate.unit,
                                style: const TextStyle(
                                  color: AppColors.inkMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => _editRate(
                            context,
                            ref,
                            rate.id,
                            '${rate.itemName} · ${rate.unit}',
                            rate.rate,
                          ),
                          child: Text('Rs. ${rate.rate}'),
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
