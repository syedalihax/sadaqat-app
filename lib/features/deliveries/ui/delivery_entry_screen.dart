import 'dart:async';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthRetryableFetchException, PostgrestException;

import '../../../core/money.dart';
import '../../../core/uuid.dart';
import '../../customers/data/customer_balance.dart';
import '../../customers/providers/customer_account_providers.dart';
import '../../customers/providers/customer_providers.dart';
import '../../offline_queue/data/pending_entry.dart';
import '../../offline_queue/providers/pending_entry_providers.dart';
import '../data/delivery_catalog.dart';
import '../providers/delivery_providers.dart';

class DeliveryEntryScreen extends ConsumerStatefulWidget {
  const DeliveryEntryScreen({super.key, required this.onAddCustomer});

  final Future<bool?> Function() onAddCustomer;

  @override
  ConsumerState<DeliveryEntryScreen> createState() =>
      _DeliveryEntryScreenState();
}

class _DeliveryEntryScreenState extends ConsumerState<DeliveryEntryScreen> {
  static const _selfPickup = '__self_pickup__';
  static const _otherMark = '__other_mark__';
  static const _brickQuantities = ['100', '400', '1000', '4000'];
  static const _brickQualities = ['1 No', '2 No', 'Kanker'];
  static const _bajriSizes = ['zero', 'adha', 'pona', 'khaka', '3/8'];
  static final _maxDeliveryTotal = Decimal.parse('999999999999.99');

  final _loadsController = TextEditingController();
  final _quantityController = TextEditingController();
  final _rateController = TextEditingController();
  final _notesController = TextEditingController();
  final _customMarkController = TextEditingController();

  DeliveryCatalog? _catalog;
  String? _itemId;
  String? _priceId;
  String? _mark;
  String? _variant;
  String? _vehicleId;
  CustomerBalance? _customer;
  DateTime _deliveryDate = DateTime.now();
  Decimal? _lastRate;
  bool _isOtherBrickQuantity = false;
  bool _isSaving = false;
  bool _isLoadingCustomers = false;
  bool _isLoadingLastRate = false;
  int _lastRateRequest = 0;
  String? _errorMessage;
  String? _lastRateError;

  @override
  void dispose() {
    _loadsController.dispose();
    _quantityController.dispose();
    _rateController.dispose();
    _notesController.dispose();
    _customMarkController.dispose();
    super.dispose();
  }

  DeliveryItem? get _selectedItem {
    final catalog = _catalog;
    if (catalog == null || _itemId == null) return null;
    for (final item in catalog.items) {
      if (item.id == _itemId) return item;
    }
    return null;
  }

  ItemPrice? get _selectedPrice {
    final catalog = _catalog;
    if (catalog == null || _priceId == null) return null;
    for (final price in catalog.prices) {
      if (price.id == _priceId && price.isActive) return price;
    }
    return null;
  }

  List<ItemPrice> get _itemPrices {
    final itemId = _itemId;
    final catalog = _catalog;
    if (itemId == null || catalog == null) return const [];
    return catalog.prices
        .where((price) => price.itemId == itemId && price.isActive)
        .toList(growable: false);
  }

  bool get _isBrick => _selectedItem?.name.toLowerCase() == 'brick';
  bool get _isRet => _selectedItem?.name.toLowerCase() == 'ret';
  bool get _isBajri => _selectedItem?.name.toLowerCase() == 'bajri';

  int? get _loads {
    final value = int.tryParse(_loadsController.text.trim());
    return value != null && value > 0 ? value : null;
  }

  Decimal? get _enteredQuantity =>
      _parseAmount(_quantityController.text, allowZero: false);

  Decimal? get _quantity {
    final price = _selectedPrice;
    if (price == null || !price.asksQuantity) return Decimal.one;
    return _enteredQuantity;
  }

  Decimal? get _rate => _parseAmount(_rateController.text, allowZero: true);

  Decimal? _parseAmount(String text, {required bool allowZero}) {
    final value = text.trim();
    if (value.isEmpty) return null;
    final parts = value.split('.');
    if (parts.length > 2 ||
        parts.any((part) => part.isNotEmpty && int.tryParse(part) == null) ||
        (parts.length == 2 && parts[1].length > 2)) {
      return null;
    }

    try {
      final amount = Decimal.parse(value);
      if (amount < Decimal.zero || (!allowZero && amount == Decimal.zero)) {
        return null;
      }
      if (amount > Decimal.parse('9999999999.99')) return null;
      return amount;
    } on FormatException {
      return null;
    }
  }

  bool get _itemDetailsComplete {
    final item = _selectedItem;
    final price = _selectedPrice;
    if (item == null || price == null) return false;
    if (price.asksQuantity && _enteredQuantity == null) return false;

    if (_isBrick) {
      final selectedMark = _mark == _otherMark
          ? _customMarkController.text.trim()
          : _mark;
      return _enteredQuantity != null &&
          selectedMark != null &&
          selectedMark.isNotEmpty &&
          _variant != null;
    }
    if (_isBajri && _variant == null) return false;
    return true;
  }

  bool get _canSave =>
      _loads != null &&
      _selectedItem != null &&
      _itemDetailsComplete &&
      _rate != null &&
      _customer != null &&
      _totalFitsDatabase &&
      !_isSaving;

  bool get _totalFitsDatabase {
    final total = _previewTotal;
    return total != null && total <= _maxDeliveryTotal;
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(cachedDeliveryCatalogProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Add delivery')),
      body: SafeArea(
        child: catalog.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => _loadError(),
          data: (snapshot) => _buildForm(snapshot),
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
              onPressed: () =>
                  ref.read(cachedDeliveryCatalogProvider.notifier).refresh(),
              child: const Text('Refresh data'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(CachedDeliveryCatalog snapshot) {
    final catalog = snapshot.catalog;
    _catalog = catalog;
    final preview = _previewTotal;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (snapshot.isCached)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Using saved delivery options from '
                '${DateFormat('dd/MM/yyyy HH:mm').format(snapshot.updatedAt)}. '
                'Rates may have changed.',
              ),
            ),
          ),
        _stepTitle('1. Loads'),
        TextField(
          key: const Key('deliveryLoadsField'),
          controller: _loadsController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Number of loads',
            hintText: 'For example, 1 or 2',
            border: OutlineInputBorder(),
          ),
          onChanged: _onLoadsChanged,
        ),
        const SizedBox(height: 20),
        _stepTitle('2. Item'),
        DropdownButtonFormField<String>(
          key: const Key('deliveryItemField'),
          initialValue: _itemId,
          decoration: const InputDecoration(
            labelText: 'Item',
            border: OutlineInputBorder(),
          ),
          items: catalog.items
              .where((item) => item.isActive)
              .map(
                (item) => DropdownMenuItem(
                  value: item.id,
                  child: Text(
                    item.kind == 'service'
                        ? '${item.name} (service)'
                        : item.name,
                  ),
                ),
              )
              .toList(growable: false),
          onChanged: _loads == null ? null : _selectItem,
        ),
        if (catalog.items.where((item) => item.isActive).isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'No active items are available. Ask the owner to check the rate list.',
            ),
          ),
        if (_itemId != null) ...[
          const SizedBox(height: 20),
          ..._buildItemSteps(catalog),
        ],
        if (_itemDetailsComplete) ...[
          const SizedBox(height: 20),
          _stepTitle('Rate'),
          TextField(
            key: const Key('deliveryRateField'),
            controller: _rateController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Rate (Rs.)',
              border: const OutlineInputBorder(),
              helperText: _lastRateHelperText,
              errorText: _rateController.text.isEmpty || _rate != null
                  ? null
                  : 'Enter a valid rate with up to 2 decimal places.',
            ),
            onChanged: (_) => setState(_resetAfterRateChange),
          ),
        ],
        if (_rate != null) ...[
          const SizedBox(height: 20),
          _stepTitle('Customer'),
          OutlinedButton.icon(
            key: const Key('selectDeliveryCustomerButton'),
            onPressed: _rate == null || _isLoadingCustomers
                ? null
                : _selectCustomer,
            icon: _isLoadingCustomers
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.person_search),
            label: Text(_customer?.name ?? 'Choose customer'),
          ),
        ],
        if (_customer != null) ...[
          const SizedBox(height: 20),
          _stepTitle('Date and vehicle'),
          OutlinedButton.icon(
            key: const Key('deliveryDateButton'),
            onPressed: _selectDate,
            icon: const Icon(Icons.calendar_today),
            label: Text(DateFormat('dd/MM/yyyy').format(_deliveryDate)),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const Key('deliveryVehicleField'),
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
              ...catalog.vehicles.map(
                (vehicle) => DropdownMenuItem(
                  value: vehicle.id,
                  child: Text(vehicle.name),
                ),
              ),
            ],
            onChanged: (value) => setState(
              () => _vehicleId = value == _selfPickup ? null : value,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('deliveryNotesField'),
            controller: _notesController,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Notes (optional)',
              border: OutlineInputBorder(),
            ),
          ),
        ],
        if (preview != null) ...[
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total preview',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    formatMoney(preview),
                    key: const Key('deliveryTotalPreview'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
          ),
          if (preview > _maxDeliveryTotal)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'This total is above the database limit. Reduce the quantity or rate.',
                key: Key('deliveryTotalLimitError'),
                textAlign: TextAlign.center,
              ),
            ),
        ],
        if (_errorMessage != null) ...[
          const SizedBox(height: 16),
          Text(
            _errorMessage!,
            key: const Key('deliveryFormError'),
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 20),
        SizedBox(
          height: 54,
          child: ElevatedButton(
            key: const Key('saveDeliveryButton'),
            onPressed: _canSave ? _save : null,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save delivery'),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildItemSteps(DeliveryCatalog catalog) {
    final item = _selectedItem;
    if (item == null) return const [];
    if (_isRet) return _buildRetSteps();
    if (_isBrick) return _buildBrickSteps(catalog);
    if (_isBajri) return _buildBajriSteps();
    return _buildMeasureStep('Measure');
  }

  List<Widget> _buildRetSteps() {
    final fields = _buildMeasureStep('Measure');
    final price = _selectedPrice;
    if (price != null && price.asksQuantity) {
      fields.add(const SizedBox(height: 16));
      fields.add(
        TextField(
          key: const Key('deliveryQuantityField'),
          controller: _quantityController,
          enabled: _priceId != null,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'How many redi?',
            border: const OutlineInputBorder(),
            errorText:
                _quantityController.text.isEmpty || _enteredQuantity != null
                ? null
                : 'Enter a quantity greater than zero.',
          ),
          onChanged: (_) => _onItemDetailsChanged(),
        ),
      );
    }
    return fields;
  }

  List<Widget> _buildBrickSteps(DeliveryCatalog catalog) {
    final fields = <Widget>[
      _stepTitle('Quantity per load'),
      Wrap(
        spacing: 8,
        children: [
          ..._brickQuantities.map(
            (quantity) => ChoiceChip(
              label: Text(quantity),
              selected:
                  !_isOtherBrickQuantity &&
                  _quantityController.text == quantity,
              onSelected: _loads == null
                  ? null
                  : (_) {
                      _isOtherBrickQuantity = false;
                      _quantityController.text = quantity;
                      _onBrickQuantityChanged();
                    },
            ),
          ),
          ChoiceChip(
            label: const Text('Other'),
            selected: _isOtherBrickQuantity,
            onSelected: _loads == null
                ? null
                : (_) {
                    _onDetailsChanged(() {
                      _isOtherBrickQuantity = true;
                      _quantityController.clear();
                      _mark = null;
                      _customMarkController.clear();
                      _variant = null;
                    });
                  },
          ),
        ],
      ),
    ];
    if (_isOtherBrickQuantity) {
      fields.add(const SizedBox(height: 12));
      fields.add(
        TextField(
          key: const Key('deliveryQuantityField'),
          controller: _quantityController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Bricks per load',
            border: const OutlineInputBorder(),
            errorText:
                _quantityController.text.isEmpty || _enteredQuantity != null
                ? null
                : 'Enter a quantity greater than zero.',
          ),
          onChanged: (_) => _onBrickQuantityChanged(),
        ),
      );
    }

    fields.add(const SizedBox(height: 20));
    fields.add(_stepTitle('Brick mark'));
    fields.add(
      DropdownButtonFormField<String>(
        key: const Key('deliveryBrickMarkField'),
        initialValue: _mark,
        decoration: const InputDecoration(
          labelText: 'Factory mark',
          border: OutlineInputBorder(),
        ),
        items: [
          ...catalog.brickMarks
              .where((mark) => mark.isActive)
              .map(
                (mark) =>
                    DropdownMenuItem(value: mark.name, child: Text(mark.name)),
              ),
          const DropdownMenuItem(value: _otherMark, child: Text('Other')),
        ],
        onChanged: _loads == null
            ? null
            : (value) {
                _customMarkController.clear();
                _onDetailsChanged(() {
                  _mark = value;
                  _variant = null;
                });
              },
      ),
    );
    if (_mark == _otherMark) {
      fields.add(const SizedBox(height: 12));
      fields.add(
        TextField(
          key: const Key('customBrickMarkField'),
          controller: _customMarkController,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            labelText: 'New factory mark',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => _onDetailsChanged(() => _variant = null),
        ),
      );
    }

    fields.add(const SizedBox(height: 20));
    fields.add(_stepTitle('Brick quality'));
    fields.add(
      DropdownButtonFormField<String>(
        key: const Key('deliveryVariantField'),
        initialValue: _variant,
        decoration: const InputDecoration(
          labelText: 'Quality',
          border: OutlineInputBorder(),
        ),
        items: _brickQualities
            .map(
              (quality) =>
                  DropdownMenuItem(value: quality, child: Text(quality)),
            )
            .toList(growable: false),
        onChanged:
            _mark == null ||
                (_mark == _otherMark &&
                    _customMarkController.text.trim().isEmpty)
            ? null
            : (value) => _onDetailsChanged(() => _variant = value),
      ),
    );
    return fields;
  }

  List<Widget> _buildBajriSteps() {
    final fields = <Widget>[
      _stepTitle('Bajri size'),
      Wrap(
        spacing: 8,
        children: _bajriSizes
            .map(
              (size) => ChoiceChip(
                label: Text(size),
                selected: _variant == size,
                onSelected: _loads == null
                    ? null
                    : (_) => _onDetailsChanged(() {
                        _variant = size;
                        _priceId = null;
                      }),
              ),
            )
            .toList(growable: false),
      ),
      const SizedBox(height: 20),
    ];
    fields.addAll(_buildMeasureStep('Measure'));
    return fields;
  }

  List<Widget> _buildMeasureStep(String label) {
    final prices = _itemPrices;
    return [
      _stepTitle(label),
      DropdownButtonFormField<String>(
        key: const Key('deliveryMeasureField'),
        initialValue: _priceId,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: prices
            .map(
              (price) =>
                  DropdownMenuItem(value: price.id, child: Text(price.unit)),
            )
            .toList(growable: false),
        onChanged: _loads == null
            ? null
            : (priceId) {
                _onDetailsChanged(() {
                  _priceId = priceId;
                  _quantityController.clear();
                });
              },
      ),
      if (prices.isEmpty)
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text('No active measures are set up for this item.'),
        ),
    ];
  }

  void _onLoadsChanged(String value) {
    setState(() {
      _itemId = null;
      _priceId = null;
      _mark = null;
      _variant = null;
      _quantityController.clear();
      _customMarkController.clear();
      _clearAfterDetailsChanged();
    });
  }

  void _selectItem(String? itemId) {
    final item = _catalog?.items.where((item) => item.id == itemId).firstOrNull;
    setState(() {
      _itemId = itemId;
      _priceId = null;
      _mark = null;
      _variant = null;
      _quantityController.clear();
      _customMarkController.clear();
      _isOtherBrickQuantity = false;
      if (item?.name.toLowerCase() == 'brick') {
        final brickPrice = _itemPrices
            .where((price) => price.unit.toLowerCase() == 'brick')
            .firstOrNull;
        _priceId = brickPrice?.id;
      }
      _clearAfterDetailsChanged();
      if (_itemDetailsComplete) {
        _rateController.text = _selectedPrice!.rate.toString();
      }
    });
  }

  void _onDetailsChanged(VoidCallback change) {
    setState(() {
      change();
      _clearAfterDetailsChanged();
      if (_itemDetailsComplete) {
        _rateController.text = _selectedPrice!.rate.toString();
      }
    });
  }

  void _onItemDetailsChanged() {
    setState(() {
      _clearAfterDetailsChanged();
      if (_itemDetailsComplete) {
        _rateController.text = _selectedPrice!.rate.toString();
      }
    });
  }

  void _onBrickQuantityChanged() {
    setState(() {
      _mark = null;
      _customMarkController.clear();
      _variant = null;
      _clearAfterDetailsChanged();
    });
  }

  void _clearAfterDetailsChanged() {
    _rateController.clear();
    _customer = null;
    _deliveryDate = DateTime.now();
    _vehicleId = null;
    _notesController.clear();
    _lastRate = null;
    _lastRateError = null;
    _isLoadingLastRate = false;
    _lastRateRequest++;
    _errorMessage = null;
  }

  void _resetAfterRateChange() {
    _customer = null;
    _deliveryDate = DateTime.now();
    _vehicleId = null;
    _notesController.clear();
    _lastRate = null;
    _lastRateError = null;
    _isLoadingLastRate = false;
    _lastRateRequest++;
    _errorMessage = null;
  }

  Decimal? get _previewTotal {
    final loads = _loads;
    final quantity = _quantity;
    final rate = _rate;
    if (loads == null ||
        !_itemDetailsComplete ||
        quantity == null ||
        rate == null) {
      return null;
    }
    return calculateDeliveryPreview(
      loads: loads,
      quantity: quantity,
      rate: rate,
    );
  }

  String? get _lastRateHelperText {
    if (_isLoadingLastRate) return 'Checking the last rate for this customer…';
    if (_lastRateError != null) return _lastRateError;
    final lastRate = _lastRate;
    return lastRate == null
        ? 'No previous rate for this customer and measure.'
        : 'Last time: ${formatMoney(lastRate)}';
  }

  Future<void> _selectCustomer() async {
    setState(() {
      _isLoadingCustomers = true;
      _errorMessage = null;
    });

    try {
      while (mounted) {
        final customers = await ref.read(activeCustomersProvider.future);
        if (!mounted) return;
        setState(() => _isLoadingCustomers = false);
        final result = await showDialog<Object>(
          context: context,
          builder: (context) => _CustomerPickerDialog(
            customers: customers,
            onAddCustomer: () => Navigator.of(context).pop('add_customer'),
          ),
        );
        if (result is CustomerBalance) {
          setState(() {
            _customer = result;
            _deliveryDate = DateTime.now();
            _vehicleId = null;
            _notesController.clear();
            _lastRate = null;
            _lastRateError = null;
          });
          await _loadLastRate(result);
          return;
        }
        if (result != 'add_customer') return;

        final saved = await widget.onAddCustomer();
        if (saved != true || !mounted) return;
        await ref.read(customerListSnapshotProvider.notifier).refresh();
        setState(() => _isLoadingCustomers = true);
      }
    } on AuthRetryableFetchException {
      _showError('No internet connection. Check your internet and try again.');
    } on SocketException {
      _showError('No internet connection. Check your internet and try again.');
    } on TimeoutException {
      _showError('Loading customers took too long. Try again.');
    } on PostgrestException {
      _showError(
        'Could not load customers. Check your internet and try again.',
      );
    } on FormatException {
      _showError('Supabase sent invalid customer details. Try again.');
    } finally {
      if (mounted) setState(() => _isLoadingCustomers = false);
    }
  }

  Future<void> _loadLastRate(CustomerBalance customer) async {
    final price = _selectedPrice;
    final item = _selectedItem;
    if (price == null || item == null) return;
    final request = ++_lastRateRequest;
    setState(() {
      _isLoadingLastRate = true;
      _lastRateError = null;
    });
    try {
      final rate = await ref
          .read(deliveryRepositoryProvider)
          .fetchLastRate(
            customerId: customer.id,
            itemId: item.id,
            unit: price.unit,
          );
      if (mounted && request == _lastRateRequest) {
        setState(() => _lastRate = rate);
      }
    } on AuthRetryableFetchException {
      _setLastRateError('Could not load the last rate.');
    } on SocketException {
      _setLastRateError('Could not load the last rate.');
    } on TimeoutException {
      _setLastRateError('Loading the last rate took too long.');
    } on PostgrestException {
      _setLastRateError('Could not load the last rate.');
    } on FormatException {
      _setLastRateError('The last rate returned by Supabase is invalid.');
    } finally {
      if (mounted && request == _lastRateRequest) {
        setState(() => _isLoadingLastRate = false);
      }
    }
  }

  void _setLastRateError(String message) {
    if (mounted) {
      setState(() {
        _lastRateError = message;
        _lastRate = null;
      });
    }
  }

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

  Future<void> _save() async {
    final loads = _loads;
    final quantity = _quantity;
    final price = _selectedPrice;
    final item = _selectedItem;
    final rate = _rate;
    final customer = _customer;
    if (loads == null ||
        quantity == null ||
        price == null ||
        item == null ||
        rate == null ||
        customer == null) {
      setState(() => _errorMessage = 'Complete all required delivery details.');
      return;
    }

    final mark = _isBrick
        ? _mark == _otherMark
              ? _customMarkController.text.trim().toUpperCase()
              : _mark
        : null;
    final entryId = newUuidV4();
    final repository = ref.read(deliveryRepositoryProvider);
    final payload = repository.buildDeliveryPayload(
      id: entryId,
      loads: loads,
      quantity: quantity,
      unit: price.unit,
      rate: rate,
      customerId: customer.id,
      itemId: item.id,
      deliveryDate: _deliveryDate,
      vehicleId: _vehicleId,
      mark: mark,
      variant: _variant,
      notes: _notesController.text,
    );

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      if (_isBrick && _mark == _otherMark) {
        await repository.saveCustomBrickMark(mark!);
        await ref.read(cachedDeliveryCatalogProvider.notifier).refresh();
      }
      final total = await repository.saveDelivery(
        id: entryId,
        loads: loads,
        quantity: quantity,
        unit: price.unit,
        rate: rate,
        customerId: customer.id,
        itemId: item.id,
        deliveryDate: _deliveryDate,
        vehicleId: _vehicleId,
        mark: mark,
        variant: _variant,
        notes: _notesController.text,
      );
      await ref.read(customerListSnapshotProvider.notifier).refresh();
      ref.invalidate(customerAccountProvider(customer.id));
      if (!mounted) return;
      setState(() => _isSaving = false);
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delivery saved'),
          content: Text('Total from database: ${formatMoney(total)}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ],
        ),
      );
      if (mounted) _resetForm();
    } on AuthRetryableFetchException {
      await _saveDeliveryOffline(entryId, payload);
    } on SocketException {
      await _saveDeliveryOffline(entryId, payload);
    } on TimeoutException {
      await _saveDeliveryOffline(entryId, payload);
    } on PostgrestException {
      _showError('Could not save delivery. Check the details and try again.');
    } on FormatException {
      _showError('Supabase returned an invalid total. Please try again.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _saveDeliveryOffline(
    String id,
    Map<String, Object?> payload,
  ) async {
    final createdBy = ref.read(pendingEntryUserIdProvider);
    if (createdBy == null) {
      _showError('Sign in again before saving this entry offline.');
      return;
    }

    try {
      await ref
          .read(pendingEntryStorageProvider)
          .add(
            PendingEntry(
              id: id,
              type: PendingEntryType.delivery,
              createdBy: createdBy,
              queuedAt: DateTime.now().toUtc(),
              payload: Map<String, dynamic>.from(payload),
            ),
          );
      ref.invalidate(pendingEntryCountProvider);
    } on PlatformException {
      _showError(
        'Could not save an offline copy. Your details are still here.',
      );
      return;
    }

    if (!mounted) return;
    setState(() => _isSaving = false);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delivery saved on this phone'),
        content: const Text(
          'It will sync when internet is back. If the server already received '
          'it, the same delivery will not be added twice.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
    if (mounted) _resetForm();
  }

  void _resetForm() {
    setState(() {
      _loadsController.clear();
      _quantityController.clear();
      _rateController.clear();
      _notesController.clear();
      _customMarkController.clear();
      _itemId = null;
      _priceId = null;
      _mark = null;
      _variant = null;
      _vehicleId = null;
      _customer = null;
      _deliveryDate = DateTime.now();
      _lastRate = null;
      _lastRateError = null;
      _isOtherBrickQuantity = false;
      _errorMessage = null;
    });
  }

  void _showError(String message) {
    if (mounted) setState(() => _errorMessage = message);
  }

  Widget _stepTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(title, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _CustomerPickerDialog extends StatefulWidget {
  const _CustomerPickerDialog({
    required this.customers,
    required this.onAddCustomer,
  });

  final List<CustomerBalance> customers;
  final VoidCallback onAddCustomer;

  @override
  State<_CustomerPickerDialog> createState() => _CustomerPickerDialogState();
}

class _CustomerPickerDialogState extends State<_CustomerPickerDialog> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final customers = widget.customers
        .where(
          (customer) =>
              query.isEmpty ||
              customer.name.toLowerCase().contains(query) ||
              _namesAreSimilar(customer.name, query),
        )
        .toList(growable: false);
    final similarCustomer = query.isEmpty
        ? null
        : widget.customers
              .where((customer) => _namesAreSimilar(customer.name, query))
              .firstOrNull;

    return AlertDialog(
      title: const Text('Choose customer'),
      content: SizedBox(
        width: 400,
        height: 400,
        child: Column(
          children: [
            TextField(
              key: const Key('deliveryCustomerSearchField'),
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                labelText: 'Search by name',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: customers.isEmpty
                  ? const Center(child: Text('No matching customers.'))
                  : ListView.builder(
                      itemCount: customers.length,
                      itemBuilder: (context, index) {
                        final customer = customers[index];
                        return ListTile(
                          title: Text(customer.name),
                          onTap: () => Navigator.of(context).pop(customer),
                        );
                      },
                    ),
            ),
            if (similarCustomer != null)
              const Text(
                'A similar name exists. Check it before adding a new customer.',
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => _addCustomer(similarCustomer),
          child: const Text('Add new customer'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  Future<void> _addCustomer(CustomerBalance? similarCustomer) async {
    if (similarCustomer != null) {
      final exactMatch =
          _normalizeName(similarCustomer.name) == _normalizeName(_query);
      final addAnyway = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            exactMatch ? 'Customer already exists' : 'Check customer name',
          ),
          content: Text(
            exactMatch
                ? '${similarCustomer.name} is already in the customer list. '
                      'Choose that customer instead.'
                : 'A similar customer already exists: ${similarCustomer.name}. '
                      'Are you sure this is a different customer?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(exactMatch ? 'Go back' : 'Choose existing'),
            ),
            if (!exactMatch)
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Add anyway'),
              ),
          ],
        ),
      );
      if (addAnyway != true || !mounted) return;
    }
    widget.onAddCustomer();
  }
}

bool _namesAreSimilar(String existingName, String enteredName) {
  final existing = _normalizeName(existingName);
  final entered = _normalizeName(enteredName);
  if (existing == entered) return true;
  if (existing.length < 6 ||
      entered.length < 6 ||
      (existing.length - entered.length).abs() > 1) {
    return false;
  }

  var existingIndex = 0;
  var enteredIndex = 0;
  var edits = 0;
  while (existingIndex < existing.length && enteredIndex < entered.length) {
    if (existing[existingIndex] == entered[enteredIndex]) {
      existingIndex++;
      enteredIndex++;
      continue;
    }
    edits++;
    if (edits > 1) return false;
    if (existing.length > entered.length) {
      existingIndex++;
    } else if (entered.length > existing.length) {
      enteredIndex++;
    } else {
      existingIndex++;
      enteredIndex++;
    }
  }

  if (existingIndex < existing.length || enteredIndex < entered.length) {
    edits++;
  }
  return edits <= 1;
}

String _normalizeName(String value) =>
    value.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
