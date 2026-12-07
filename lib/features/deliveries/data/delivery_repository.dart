import 'package:decimal/decimal.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/uuid.dart';
import 'delivery_catalog.dart';

class DeliveryRepository {
  const DeliveryRepository(this._client);

  final SupabaseClient _client;

  Future<DeliveryCatalog> fetchCatalog() async {
    final itemRows = await _client
        .from('items')
        .select('id,name,kind,is_active')
        .order('name');
    final priceRows = await _client
        .from('item_prices')
        .select(
          'id,item_id,unit,rate,redi_per_unit,asks_quantity,sort_order,is_active',
        )
        .order('sort_order');
    final vehicleRows = await _client
        .from('vehicles')
        .select('id,name')
        .eq('is_active', true)
        .order('name');
    final markRows = await _client
        .from('brick_marks')
        .select('id,name,is_active')
        .order('name');

    return DeliveryCatalog(
      items: itemRows.map(DeliveryItem.fromMap).toList(growable: false),
      prices: priceRows.map(ItemPrice.fromMap).toList(growable: false),
      vehicles: vehicleRows
          .map(DeliveryVehicle.fromMap)
          .toList(growable: false),
      brickMarks: markRows.map(BrickMark.fromMap).toList(growable: false),
    );
  }

  Future<String> fetchCurrentUserRole() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('A signed-in user is required.');
    }
    final row = await _client
        .from('profiles')
        .select('role')
        .eq('id', userId)
        .single();
    final role = row['role'];
    if (role is! String) {
      throw const FormatException('Invalid profile role.');
    }
    return role;
  }

  Future<Decimal?> fetchLastRate({
    required String customerId,
    required String itemId,
    required String unit,
  }) async {
    final row = await _client
        .from('deliveries')
        .select('rate')
        .eq('customer_id', customerId)
        .eq('item_id', itemId)
        .eq('unit', unit)
        .isFilter('deleted_at', null)
        .order('delivery_date', ascending: false)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    if (row == null) return null;

    final rate = row['rate'];
    if (rate == null) {
      throw const FormatException('Invalid previous delivery rate.');
    }
    return Decimal.parse(rate.toString());
  }

  Future<Decimal> saveDelivery({
    String? id,
    required int loads,
    required Decimal quantity,
    required String unit,
    required Decimal rate,
    required String customerId,
    required String itemId,
    required DateTime deliveryDate,
    String? vehicleId,
    String? mark,
    String? variant,
    String? notes,
  }) async {
    final values = buildDeliveryPayload(
      id: id ?? newUuidV4(),
      loads: loads,
      quantity: quantity,
      unit: unit,
      rate: rate,
      customerId: customerId,
      itemId: itemId,
      deliveryDate: deliveryDate,
      vehicleId: vehicleId,
      mark: mark,
      variant: variant,
      notes: notes,
    );
    final row = await _client
        .from('deliveries')
        .insert(values)
        .select('total')
        .single();
    final total = row['total'];
    if (total == null) {
      throw const FormatException(
        'Database did not return the delivery total.',
      );
    }
    return Decimal.parse(total.toString());
  }

  Map<String, Object?> buildDeliveryPayload({
    required String id,
    required int loads,
    required Decimal quantity,
    required String unit,
    required Decimal rate,
    required String customerId,
    required String itemId,
    required DateTime deliveryDate,
    String? vehicleId,
    String? mark,
    String? variant,
    String? notes,
  }) => {
    'id': id,
    'loads': loads,
    'quantity': quantity.toString(),
    'unit': unit,
    'rate': rate.toString(),
    'customer_id': customerId,
    'item_id': itemId,
    'delivery_date': _dateOnly(deliveryDate),
    'vehicle_id': vehicleId,
    'mark': mark,
    'variant': variant,
    'notes': _optionalText(notes),
  };

  Future<Decimal> updateDelivery({
    required String id,
    required int loads,
    required Decimal quantity,
    required String unit,
    required Decimal rate,
    required String customerId,
    required String itemId,
    required DateTime deliveryDate,
    String? vehicleId,
    String? mark,
    String? variant,
    String? notes,
  }) async {
    final row = await _client
        .from('deliveries')
        .update({
          'loads': loads,
          'quantity': quantity.toString(),
          'unit': unit.trim(),
          'rate': rate.toString(),
          'customer_id': customerId,
          'item_id': itemId,
          'delivery_date': _dateOnly(deliveryDate),
          'vehicle_id': vehicleId,
          'mark': _optionalText(mark),
          'variant': _optionalText(variant),
          'notes': _optionalText(notes),
        })
        .eq('id', id)
        .select('total')
        .single();
    final total = row['total'];
    if (total == null) {
      throw const FormatException(
        'Database did not return the updated delivery total.',
      );
    }
    return Decimal.parse(total.toString());
  }

  Future<void> softDeleteDelivery(String id) async {
    await _client
        .from('deliveries')
        .update({'deleted_at': DateTime.now().toIso8601String()})
        .eq('id', id)
        .select('id')
        .single();
  }

  Future<void> saveCustomBrickMark(String name) async {
    final normalized = name.trim().toUpperCase();
    if (normalized.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Brick mark is required.');
    }
    try {
      await _client.from('brick_marks').insert({
        'name': normalized,
        'is_active': true,
      });
    } on PostgrestException catch (error) {
      if (error.code != '23505') rethrow;
    }
  }

  Future<void> updateRate(String priceId, Decimal rate) async {
    await _client
        .from('item_prices')
        .update({'rate': rate.toString()})
        .eq('id', priceId);
  }

  Future<void> savePrice({
    required String itemId,
    required String unit,
    required Decimal rate,
    required bool asksQuantity,
    Decimal? rediPerUnit,
  }) async {
    await _client.from('item_prices').insert({
      'item_id': itemId,
      'unit': unit.trim(),
      'rate': rate.toString(),
      'asks_quantity': asksQuantity,
      'redi_per_unit': rediPerUnit?.toString(),
    });
  }

  Future<void> setPriceActive(String priceId, bool isActive) async {
    await _client
        .from('item_prices')
        .update({'is_active': isActive})
        .eq('id', priceId);
  }

  Future<void> setBrickMarkActive(String markId, bool isActive) async {
    await _client
        .from('brick_marks')
        .update({'is_active': isActive})
        .eq('id', markId);
  }

  Future<void> saveBrickMark(String name) async {
    final normalized = name.trim().toUpperCase();
    if (normalized.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Brick mark is required.');
    }
    await _client.from('brick_marks').upsert({
      'name': normalized,
      'is_active': true,
    }, onConflict: 'name');
  }

  String? _optionalText(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  String _dateOnly(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}
