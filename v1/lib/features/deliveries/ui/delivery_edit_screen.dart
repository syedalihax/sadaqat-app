import 'dart:async';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthRetryableFetchException, PostgrestException;

import '../../customers/data/customer_account.dart';
import '../../customers/data/customer_balance.dart';
import '../../customers/providers/customer_account_providers.dart';
import '../data/delivery_catalog.dart';
import '../providers/delivery_providers.dart';

class DeliveryEditArguments {
  const DeliveryEditArguments({required this.customer, required this.delivery});

  final CustomerBalance customer;
  final CustomerAccountDelivery delivery;
}

class DeliveryEditScreen extends ConsumerStatefulWidget {
  const DeliveryEditScreen({
    super.key,
    required this.customer,
    required this.delivery,
  });

  final CustomerBalance customer;
  final CustomerAccountDelivery delivery;

  @override
  ConsumerState<DeliveryEditScreen> createState() => _DeliveryEditScreenState();
}

class _DeliveryEditScreenState extends ConsumerState<DeliveryEditScreen> {
  static const _selfPickup = '__self_pickup__';
  static final _maxFieldAmount = Decimal.parse('9999999999.99');

  final _loadsController = TextEditingController();
  final _quantityController = TextEditingController();
  final _unitController = TextEditingController();
  final _rateController = TextEditingController();
  final _markController = TextEditingController();
  final _variantController = TextEditingController();
  final _notesController = TextEditingController();

  late String _itemId;
  String? _vehicleId;
  late DateTime _deliveryDate;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final delivery = widget.delivery;
    _loadsController.text = delivery.loads.toString();
    _quantityController.text = delivery.quantity.toString();
    _unitController.text = delivery.unit;
    _rateController.text = delivery.rate.toString();
    _markController.text = delivery.mark ?? '';
    _variantController.text = delivery.variant ?? '';
    _notesController.text = delivery.notes ?? '';
    _itemId = delivery.itemId;
    _vehicleId = delivery.vehicleId;
    _deliveryDate = delivery.deliveryDate;
  }

  @override
  void dispose() {
    _loadsController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _rateController.dispose();
    _markController.dispose();
    _variantController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  int? get _loads {
    final value = int.tryParse(_loadsController.text.trim());
    return value != null && value > 0 && value <= 2147483647 ? value : null;
  }

  Decimal? _amount(String text, {required bool allowZero}) {
    final value = text.trim();
    final parts = value.split('.');
    if (value.isEmpty ||
        parts.length > 2 ||
        parts.any((part) => part.isNotEmpty && int.tryParse(part) == null) ||
        (parts.length == 2 && parts[1].length > 2)) {
      return null;
    }

    try {
      final amount = Decimal.parse(value);
      if (amount > _maxFieldAmount ||
          amount < Decimal.zero ||
          (!allowZero && amount == Decimal.zero)) {
        return null;
      }
      return amount;
    } on FormatException {
      return null;
    }
  }

  Decimal? get _quantity => _amount(_quantityController.text, allowZero: false);
  Decimal? get _rate => _amount(_rateController.text, allowZero: true);

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(deliveryCatalogProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Edit delivery')),
      body: SafeArea(
        child: catalog.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => _loadError(),
          data: _buildForm,
        ),
      ),
    );
  }

  Widget _loadError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Could not load delivery options. Check your internet and try again.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.invalidate(deliveryCatalogProvider),
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(DeliveryCatalog catalog) {
    final items = catalog.items
        .where((item) => item.isActive || item.id == widget.delivery.itemId)
        .toList(growable: false);
    final vehicles = [
      ...catalog.vehicles,
      if (_vehicleId != null &&
          !catalog.vehicles.any((vehicle) => vehicle.id == _vehicleId))
        DeliveryVehicle(
          id: _vehicleId!,
          name: widget.delivery.vehicleName ?? 'Previous vehicle',
        ),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Customer: ${widget.customer.name}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          key: const Key('editDeliveryItemField'),
          initialValue: _itemId,
          decoration: const InputDecoration(
            labelText: 'Item',
            border: OutlineInputBorder(),
          ),
          items: items
              .map(
                (item) =>
                    DropdownMenuItem(value: item.id, child: Text(item.name)),
              )
              .toList(growable: false),
          onChanged: _isSaving
              ? null
              : (value) {
                  if (value != null) setState(() => _itemId = value);
                },
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('editDeliveryLoadsField'),
          controller: _loadsController,
          enabled: !_isSaving,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Number of loads',
            border: const OutlineInputBorder(),
            errorText: _loadsController.text.isEmpty || _loads != null
                ? null
                : 'Enter a whole number greater than zero.',
          ),
          onChanged: (_) => setState(() => _errorMessage = null),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('editDeliveryQuantityField'),
          controller: _quantityController,
          enabled: !_isSaving,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Quantity per load',
            border: const OutlineInputBorder(),
            errorText: _quantityController.text.isEmpty || _quantity != null
                ? null
                : 'Enter a quantity greater than zero, with up to 2 decimals.',
          ),
          onChanged: (_) => setState(() => _errorMessage = null),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('editDeliveryUnitField'),
          controller: _unitController,
          enabled: !_isSaving,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Measure',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() => _errorMessage = null),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('editDeliveryRateField'),
          controller: _rateController,
          enabled: !_isSaving,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Rate (Rs.)',
            border: const OutlineInputBorder(),
            errorText: _rateController.text.isEmpty || _rate != null
                ? null
                : 'Enter a non-negative rate, with up to 2 decimals.',
          ),
          onChanged: (_) => setState(() => _errorMessage = null),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          key: const Key('editDeliveryDateButton'),
          onPressed: _isSaving ? null : _selectDate,
          icon: const Icon(Icons.calendar_today),
          label: Text(DateFormat('dd/MM/yyyy').format(_deliveryDate)),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          key: const Key('editDeliveryVehicleField'),
          initialValue: _vehicleId ?? _selfPickup,
          decoration: const InputDecoration(
            labelText: 'Vehicle (optional)',
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem(
              value: _selfPickup,
              child: Text('Customer pickup'),
            ),
            ...vehicles.map(
              (vehicle) => DropdownMenuItem(
                value: vehicle.id,
                child: Text(vehicle.name),
              ),
            ),
          ],
          onChanged: _isSaving
              ? null
              : (value) => setState(
                  () => _vehicleId = value == _selfPickup ? null : value,
                ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('editDeliveryMarkField'),
          controller: _markController,
          enabled: !_isSaving,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'Factory mark (optional)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('editDeliveryVariantField'),
          controller: _variantController,
          enabled: !_isSaving,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Quality or size (optional)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('editDeliveryNotesField'),
          controller: _notesController,
          enabled: !_isSaving,
          textCapitalization: TextCapitalization.sentences,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Notes (optional)',
            border: OutlineInputBorder(),
          ),
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 16),
          Text(
            _errorMessage!,
            key: const Key('editDeliveryError'),
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 20),
        SizedBox(
          height: 54,
          child: ElevatedButton(
            key: const Key('saveDeliveryChangesButton'),
            onPressed: _canSave && !_isSaving ? () => _save(catalog) : null,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save changes'),
          ),
        ),
      ],
    );
  }

  bool get _canSave =>
      _loads != null &&
      _quantity != null &&
      _rate != null &&
      _itemId.isNotEmpty &&
      _unitController.text.trim().isNotEmpty;

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _deliveryDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selected != null && mounted) {
      setState(() => _deliveryDate = selected);
    }
  }

  Future<void> _save(DeliveryCatalog catalog) async {
    final loads = _loads;
    final quantity = _quantity;
    final rate = _rate;
    if (loads == null ||
        quantity == null ||
        rate == null ||
        !catalog.items.any((item) => item.id == _itemId)) {
      setState(() => _errorMessage = 'Complete all required delivery details.');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await ref
          .read(deliveryRepositoryProvider)
          .updateDelivery(
            id: widget.delivery.id,
            loads: loads,
            quantity: quantity,
            unit: _unitController.text,
            rate: rate,
            customerId: widget.customer.id,
            itemId: _itemId,
            deliveryDate: _deliveryDate,
            vehicleId: _vehicleId,
            mark: _markController.text,
            variant: _variantController.text,
            notes: _notesController.text,
          );
      ref.invalidate(customerAccountProvider(widget.customer.id));
      ref.invalidate(deliveryCatalogProvider);
      if (mounted) Navigator.of(context).pop(true);
    } on AuthRetryableFetchException {
      _showError('No internet connection. Your changes are still here.');
    } on SocketException {
      _showError('No internet connection. Your changes are still here.');
    } on TimeoutException {
      _showError('Saving took too long. Your changes are still here.');
    } on PostgrestException {
      _showError('Could not update delivery. Check the details and try again.');
    } on FormatException {
      _showError('Supabase returned an invalid total. Please try again.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showError(String message) {
    if (mounted) setState(() => _errorMessage = message);
  }
}
