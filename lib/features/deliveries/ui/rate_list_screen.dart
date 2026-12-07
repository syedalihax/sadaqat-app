import 'dart:async';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthRetryableFetchException, PostgrestException;

import '../../../core/money.dart';
import '../data/delivery_catalog.dart';
import '../providers/delivery_providers.dart';

class RateListScreen extends ConsumerStatefulWidget {
  const RateListScreen({super.key});

  @override
  ConsumerState<RateListScreen> createState() => _RateListScreenState();
}

class _RateListScreenState extends ConsumerState<RateListScreen> {
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(deliveryCatalogProvider);
    final role = ref.watch(currentUserRoleProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Rate list')),
      body: catalog.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _loadError(),
        data: (data) => role.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => _loadError(),
          data: (userRole) => _buildList(data, isOwner: userRole == 'owner'),
        ),
      ),
      floatingActionButton: role.asData?.value == 'owner'
          ? FloatingActionButton.extended(
              key: const Key('addMeasureButton'),
              onPressed: _isSaving ? null : _addMeasure,
              icon: const Icon(Icons.add),
              label: const Text('Add measure'),
            )
          : null,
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
              'Could not load rates. Check your internet and try again.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                ref.invalidate(deliveryCatalogProvider);
                ref.invalidate(currentUserRoleProvider);
              },
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(DeliveryCatalog catalog, {required bool isOwner}) {
    final activeItems = catalog.items.where((item) => item.isActive);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: [
        if (!isOwner)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text('Only the owner can change rates and marks.'),
          ),
        ...activeItems.map((item) {
          final prices = catalog.prices
              .where((price) => price.itemId == item.id)
              .toList(growable: false);
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    item.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (prices.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text('No measures have been added.'),
                    ),
                  ...prices.map(
                    (price) => _PriceTile(
                      price: price,
                      showZeroDecimals: item.name == 'Brick',
                      isOwner: isOwner,
                      onEdit: () => _editRate(price),
                      onToggle: (active) => _setPriceActive(price, active),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Brick marks',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                ...catalog.brickMarks.map(
                  (mark) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(mark.name),
                    subtitle: mark.isActive ? null : const Text('Inactive'),
                    trailing: isOwner
                        ? Switch(
                            value: mark.isActive,
                            onChanged: _isSaving
                                ? null
                                : (active) => _setMarkActive(mark, active),
                          )
                        : null,
                  ),
                ),
                if (isOwner)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      key: const Key('addBrickMarkButton'),
                      onPressed: _isSaving ? null : _addBrickMark,
                      icon: const Icon(Icons.add),
                      label: const Text('Add brick mark'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _editRate(ItemPrice price) async {
    final value = await showDialog<String>(
      context: context,
      builder: (context) => _RateDialog(price: price),
    );
    if (value == null || !mounted) return;
    final rate = _parseRate(value);
    if (rate == null) {
      _showMessage('Enter a non-negative rate with up to 2 decimal places.');
      return;
    }

    await _runAction(
      () => ref.read(deliveryRepositoryProvider).updateRate(price.id, rate),
      'Could not update the rate. Check your internet and try again.',
    );
  }

  Future<void> _addMeasure() async {
    final catalog = ref.read(deliveryCatalogProvider).asData?.value;
    if (catalog == null) return;
    final price = await showDialog<NewPrice>(
      context: context,
      builder: (context) => _AddPriceDialog(
        items: catalog.items.where((item) => item.isActive).toList(),
      ),
    );
    if (price == null || !mounted) return;
    await _runAction(
      () => ref
          .read(deliveryRepositoryProvider)
          .savePrice(
            itemId: price.itemId,
            unit: price.unit,
            rate: price.rate,
            asksQuantity: price.asksQuantity,
            rediPerUnit: price.rediPerUnit,
          ),
      'Could not add the measure. Check the details and try again.',
    );
  }

  Future<void> _addBrickMark() async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => const _BrickMarkDialog(),
    );
    if (name == null || !mounted) return;
    await _runAction(
      () => ref.read(deliveryRepositoryProvider).saveBrickMark(name),
      'Could not save the brick mark. Check the name and try again.',
    );
  }

  Future<void> _setPriceActive(ItemPrice price, bool active) async {
    await _runAction(
      () =>
          ref.read(deliveryRepositoryProvider).setPriceActive(price.id, active),
      'Could not update the measure. Check your internet and try again.',
    );
  }

  Future<void> _setMarkActive(BrickMark mark, bool active) async {
    await _runAction(
      () => ref
          .read(deliveryRepositoryProvider)
          .setBrickMarkActive(mark.id, active),
      'Could not update the brick mark. Check your internet and try again.',
    );
  }

  Future<void> _runAction(
    Future<void> Function() action,
    String failureMessage,
  ) async {
    setState(() => _isSaving = true);
    try {
      await action();
      ref.invalidate(deliveryCatalogProvider);
    } on AuthRetryableFetchException {
      _showMessage(
        'No internet connection. Check your internet and try again.',
      );
    } on SocketException {
      _showMessage(
        'No internet connection. Check your internet and try again.',
      );
    } on TimeoutException {
      _showMessage('This took too long. Check your internet and try again.');
    } on PostgrestException {
      _showMessage(failureMessage);
    } on FormatException {
      _showMessage('Supabase returned invalid data. Please try again.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Decimal? _parseRate(String value) {
    final parts = value.trim().split('.');
    if (parts.length > 2 ||
        parts.any((part) => part.isNotEmpty && int.tryParse(part) == null) ||
        (parts.length == 2 && parts[1].length > 2)) {
      return null;
    }
    try {
      final rate = Decimal.parse(value.trim());
      if (rate < Decimal.zero || rate > Decimal.parse('9999999999.99')) {
        return null;
      }
      return rate;
    } on FormatException {
      return null;
    }
  }

  void _showMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

class _PriceTile extends StatelessWidget {
  const _PriceTile({
    required this.price,
    required this.showZeroDecimals,
    required this.isOwner,
    required this.onEdit,
    required this.onToggle,
  });

  final ItemPrice price;
  final bool showZeroDecimals;
  final bool isOwner;
  final VoidCallback onEdit;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(price.unit),
      subtitle: Text(
        '${formatMoney(price.rate, showZeroDecimals: showZeroDecimals)}${price.isActive ? '' : ' · Inactive'}',
      ),
      trailing: isOwner
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Edit ${price.unit} rate',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                ),
                Switch(value: price.isActive, onChanged: onToggle),
              ],
            )
          : null,
    );
  }
}

class _RateDialog extends StatefulWidget {
  const _RateDialog({required this.price});

  final ItemPrice price;

  @override
  State<_RateDialog> createState() => _RateDialogState();
}

class _RateDialogState extends State<_RateDialog> {
  late final TextEditingController _controller;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.price.rate.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Rate for ${widget.price.unit}'),
      content: TextField(
        key: const Key('editRateField'),
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: 'Rate (Rs.)',
          errorText: _errorMessage,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          key: const Key('saveRateButton'),
          onPressed: () {
            if (_parseRate(_controller.text) == null) {
              setState(
                () => _errorMessage =
                    'Enter a non-negative rate with up to 2 decimal places.',
              );
              return;
            }
            Navigator.of(context).pop(_controller.text.trim());
          },
          child: const Text('Save rate'),
        ),
      ],
    );
  }

  Decimal? _parseRate(String value) {
    try {
      final rate = Decimal.parse(value.trim());
      if (rate < Decimal.zero ||
          rate > Decimal.parse('9999999999.99') ||
          (value.contains('.') && value.split('.').last.length > 2)) {
        return null;
      }
      return rate;
    } on FormatException {
      return null;
    }
  }
}

class NewPrice {
  const NewPrice({
    required this.itemId,
    required this.unit,
    required this.rate,
    required this.asksQuantity,
    this.rediPerUnit,
  });

  final String itemId;
  final String unit;
  final Decimal rate;
  final bool asksQuantity;
  final Decimal? rediPerUnit;
}

class _AddPriceDialog extends StatefulWidget {
  const _AddPriceDialog({required this.items});

  final List<DeliveryItem> items;

  @override
  State<_AddPriceDialog> createState() => _AddPriceDialogState();
}

class _AddPriceDialogState extends State<_AddPriceDialog> {
  final _unitController = TextEditingController();
  final _rateController = TextEditingController();
  final _rediController = TextEditingController();
  late String? _itemId = widget.items.isEmpty ? null : widget.items.first.id;
  bool _asksQuantity = false;
  String? _errorMessage;

  @override
  void dispose() {
    _unitController.dispose();
    _rateController.dispose();
    _rediController.dispose();
    super.dispose();
  }

  bool get _isRet =>
      widget.items.where((item) => item.id == _itemId).firstOrNull?.name ==
      'Ret';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add measure'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              key: const Key('newMeasureItemField'),
              initialValue: _itemId,
              decoration: const InputDecoration(labelText: 'Item'),
              items: widget.items
                  .map(
                    (item) => DropdownMenuItem(
                      value: item.id,
                      child: Text(item.name),
                    ),
                  )
                  .toList(growable: false),
              onChanged: (value) => setState(() => _itemId = value),
            ),
            TextField(
              key: const Key('newMeasureUnitField'),
              controller: _unitController,
              decoration: const InputDecoration(labelText: 'Measure name'),
            ),
            TextField(
              key: const Key('newMeasureRateField'),
              controller: _rateController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Rate (Rs.)'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Ask for quantity'),
              value: _asksQuantity,
              onChanged: (value) => setState(() => _asksQuantity = value),
            ),
            if (_isRet)
              TextField(
                key: const Key('newMeasureRediField'),
                controller: _rediController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Redi in this measure (optional)',
                ),
              ),
            if (_errorMessage != null)
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          key: const Key('saveMeasureButton'),
          onPressed: _save,
          child: const Text('Add measure'),
        ),
      ],
    );
  }

  void _save() {
    final unit = _unitController.text.trim();
    final rate = _parseRate(_rateController.text);
    final rediPerUnit = _rediController.text.trim().isEmpty
        ? null
        : _parseRate(_rediController.text);
    if (_itemId == null ||
        unit.isEmpty ||
        rate == null ||
        (_rediController.text.trim().isNotEmpty && rediPerUnit == null)) {
      setState(() => _errorMessage = 'Enter a valid item, measure and rate.');
      return;
    }
    Navigator.of(context).pop(
      NewPrice(
        itemId: _itemId!,
        unit: unit,
        rate: rate,
        asksQuantity: _asksQuantity,
        rediPerUnit: rediPerUnit,
      ),
    );
  }

  Decimal? _parseRate(String value) {
    try {
      final rate = Decimal.parse(value.trim());
      if (rate < Decimal.zero ||
          rate > Decimal.parse('9999999999.99') ||
          (value.contains('.') && value.split('.').last.length > 2)) {
        return null;
      }
      return rate;
    } on FormatException {
      return null;
    }
  }
}

class _BrickMarkDialog extends StatefulWidget {
  const _BrickMarkDialog();

  @override
  State<_BrickMarkDialog> createState() => _BrickMarkDialogState();
}

class _BrickMarkDialogState extends State<_BrickMarkDialog> {
  final _controller = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add brick mark'),
      content: TextField(
        key: const Key('newBrickMarkField'),
        controller: _controller,
        textCapitalization: TextCapitalization.characters,
        decoration: InputDecoration(
          labelText: 'Factory mark',
          errorText: _errorMessage,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          key: const Key('saveBrickMarkButton'),
          onPressed: () {
            final name = _controller.text.trim();
            if (name.isEmpty) {
              setState(() => _errorMessage = 'Enter a factory mark.');
              return;
            }
            Navigator.of(context).pop(name);
          },
          child: const Text('Save mark'),
        ),
      ],
    );
  }
}
