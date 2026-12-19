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
import '../data/delivery_repository.dart';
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
  DateTime _date = businessToday;
  String? _customerId;
  String? _vehicleId;
  String? _projectId;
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
      AppNotification.show(
        context,
        'Customer aur item zaroori hain.',
        type: AppNotificationType.warning,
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
            projectId: _projectId,
          );
      ref.invalidate(deliveryListProvider);
      if (mounted) context.pop();
    } catch (_) {
      if (!mounted) return;
      AppNotification.show(
        context,
        'Delivery save nahi hui.',
        type: AppNotificationType.error,
      );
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
        loading: () => SkeletonLoading(
          child: ListView(
            padding: EdgeInsets.all(16),
            physics: NeverScrollableScrollPhysics(),
            children: [
              SkeletonCard(height: 100, radius: 16),
              SizedBox(height: 12),
              SkeletonGrid(columns: 3, itemCount: 3),
              SizedBox(height: 16),
              SkeletonCard(height: 70, radius: 16),
              SizedBox(height: 12),
              SkeletonCard(height: 120, radius: 16),
            ],
          ),
        ),
        error: (error, stackTrace) =>
            const Center(child: Text('Options load nahi hue.')),
        data: (data) {
          final selectedItem = _itemId == null
              ? null
              : data.items.firstWhere((item) => item.id == _itemId);
          final itemRates = selectedItem == null
              ? <DeliveryRate>[]
              : data.rates
                    .where((rate) => rate.itemId == selectedItem.id)
                    .toList();
          final units = <String>{
            if (selectedItem != null && selectedItem.defaultUnit.isNotEmpty)
              selectedItem.defaultUnit,
            for (final rate in itemRates)
              if (rate.unit.isNotEmpty) rate.unit,
          };
          return SingleChildScrollView(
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
                        firstDate: earliestBusinessDate,
                        lastDate: businessDatePickerLastDate(
                          futureWindow: const Duration(days: 365),
                        ),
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
                        DropdownMenuItem(
                          value: item.id,
                          child: Text(item.name),
                        ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      final item = data.items.firstWhere(
                        (candidate) => candidate.id == value,
                      );
                      final initialRate = prefilledDeliveryRate(
                        item,
                        data.rates,
                      );
                      setState(() {
                        _itemId = value;
                        _unit = initialRate?.unit ?? item.defaultUnit;
                        _rate.text = (initialRate?.rate ?? item.defaultRate)
                            .toString();
                        if (item.name != 'Int') {
                          _mark = '';
                          _variant = '';
                        }
                      });
                    },
                  ),
                  if (selectedItem != null) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _unit.isEmpty
                          ? selectedItem.defaultUnit
                          : _unit,
                      decoration: const InputDecoration(
                        labelText: 'Unit / measure',
                        filled: true,
                        fillColor: AppColors.surfaceCard,
                      ),
                      items: [
                        for (final unit in units)
                          DropdownMenuItem(value: unit, child: Text(unit)),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        final matchingRates = itemRates
                            .where((rate) => rate.unit == value)
                            .toList();
                        setState(() {
                          _unit = value;
                          _rate.text =
                              (matchingRates.isNotEmpty
                                      ? matchingRates.first.rate
                                      : selectedItem.defaultRate)
                                  .toString();
                        });
                      },
                    ),
                  ],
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
                    initialValue: _vehicleId ?? '',
                    decoration: const InputDecoration(
                      labelText: 'Vehicle',
                      filled: true,
                      fillColor: AppColors.surfaceCard,
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: '',
                        child: Text('Customer pickup'),
                      ),
                      for (final vehicle in data.vehicles)
                        DropdownMenuItem(
                          value: vehicle.id,
                          child: Text(vehicle.name),
                        ),
                    ],
                    onChanged: (value) => setState(
                      () => _vehicleId = value == null || value.isEmpty
                          ? null
                          : value,
                    ),
                  ),
                  if (data.projects.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _projectId ?? '',
                      decoration: const InputDecoration(
                        labelText: 'Project (optional)',
                        filled: true,
                        fillColor: AppColors.surfaceCard,
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: '',
                          child: Text('Not linked to a project'),
                        ),
                        for (final project in data.projects)
                          DropdownMenuItem(
                            value: project.id,
                            child: Text(project.name),
                          ),
                      ],
                      onChanged: (value) => setState(
                        () => _projectId = value == null || value.isEmpty
                            ? null
                            : value,
                      ),
                    ),
                  ],
                  if (selectedItem?.name == 'Int') ...[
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
                        DropdownMenuItem(
                          value: 'Kanker',
                          child: Text('Kanker'),
                        ),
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
          );
        },
      ),
    );
  }
}
