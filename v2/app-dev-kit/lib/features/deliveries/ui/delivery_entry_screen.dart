// ignore: deprecated_member_use
import 'package:decimal/decimal.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/delivery_providers.dart';

class DeliveryEntryScreen extends ConsumerStatefulWidget {
  const DeliveryEntryScreen({super.key});

  @override
  ConsumerState<DeliveryEntryScreen> createState() =>
      _DeliveryEntryScreenState();
}

class _DeliveryEntryScreenState extends ConsumerState<DeliveryEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _loads = TextEditingController(text: '1');
  final _quantity = TextEditingController(text: '1');
  final _rate = TextEditingController(text: '0');
  DateTime _date = DateTime.now();
  String? _customerId;
  String? _vehicleId;
  String? _itemId;
  String _unit = '';
  String _mark = '';
  String _variant = '';
  bool _saving = false;

  @override
  void dispose() {
    _loads.dispose();
    _quantity.dispose();
    _rate.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_customerId == null || _itemId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Customer aur item zaroori hain.')),
      );
      return;
    }
    final loads = int.tryParse(_loads.text) ?? 0;
    final quantity = Decimal.tryParse(_quantity.text);
    final rate = Decimal.tryParse(_rate.text);
    if (loads <= 0 || quantity == null || rate == null) return;

    setState(() => _saving = true);
    try {
      await ref
          .read(deliveryRepositoryProvider)
          .addDelivery(
            date: _date,
            customerId: _customerId!,
            vehicleId: _vehicleId ?? '',
            itemId: _itemId!,
            loads: loads,
            quantity: quantity,
            unit: _unit.isEmpty ? 'unit' : _unit,
            rate: rate,
            mark: _mark,
            variant: _variant,
          );
      ref.invalidate(deliveryListProvider);
      if (mounted) context.pop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Delivery save nahi hui.')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(deliveryCatalogProvider);
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text('Add Delivery'),
      ),
      body: catalog.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            const Center(child: Text('Options load nahi hue.')),
        data: (data) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime(2027),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) setState(() => _date = date);
                  },
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text('${_date.day}/${_date.month}/${_date.year}'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _loads,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Number of loads',
                    filled: true,
                    fillColor: AppColors.surfaceCard,
                  ),
                  validator: (value) =>
                      int.tryParse(value ?? '') == null ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _itemId,
                  decoration: const InputDecoration(
                    labelText: 'Item',
                    filled: true,
                    fillColor: AppColors.surfaceCard,
                  ),
                  items: [
                    for (final item in data.items)
                      DropdownMenuItem(value: item.id, child: Text(item.name)),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _itemId = value;
                      _unit =
                          data.items
                                  .firstWhere((item) => item.id == value)
                                  .name ==
                              'Int'
                          ? 'brick'
                          : 'unit';
                    });
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _quantity,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Quantity per load',
                    filled: true,
                    fillColor: AppColors.surfaceCard,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _customerId,
                  decoration: const InputDecoration(
                    labelText: 'Customer',
                    filled: true,
                    fillColor: AppColors.surfaceCard,
                  ),
                  items: [
                    for (final customer in data.customers)
                      DropdownMenuItem(
                        value: customer.id,
                        child: Text(customer.name),
                      ),
                  ],
                  onChanged: (value) => setState(() => _customerId = value),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _vehicleId,
                  decoration: const InputDecoration(
                    labelText: 'Vehicle',
                    filled: true,
                    fillColor: AppColors.surfaceCard,
                  ),
                  items: [
                    for (final vehicle in data.vehicles)
                      DropdownMenuItem(
                        value: vehicle.id,
                        child: Text(vehicle.name),
                      ),
                  ],
                  onChanged: (value) => setState(() => _vehicleId = value),
                ),
                if (_itemId != null &&
                    data.items.where((item) => item.id == _itemId).first.name ==
                        'Int') ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _mark.isEmpty ? null : _mark,
                    decoration: const InputDecoration(
                      labelText: 'Brick mark',
                      filled: true,
                      fillColor: AppColors.surfaceCard,
                    ),
                    items: [
                      for (final mark in data.marks)
                        DropdownMenuItem(
                          value: mark.name,
                          child: Text(mark.name),
                        ),
                    ],
                    onChanged: (value) => setState(() => _mark = value ?? ''),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _variant.isEmpty ? null : _variant,
                    decoration: const InputDecoration(
                      labelText: 'Brick quality',
                      filled: true,
                      fillColor: AppColors.surfaceCard,
                    ),
                    items: const [
                      DropdownMenuItem(value: '1 No', child: Text('1 No')),
                      DropdownMenuItem(value: '2 No', child: Text('2 No')),
                      DropdownMenuItem(value: 'Kanker', child: Text('Kanker')),
                    ],
                    onChanged: (value) =>
                        setState(() => _variant = value ?? ''),
                  ),
                ],
                const SizedBox(height: 12),
                TextFormField(
                  controller: _rate,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Rate',
                    filled: true,
                    fillColor: AppColors.surfaceCard,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Save Delivery'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
