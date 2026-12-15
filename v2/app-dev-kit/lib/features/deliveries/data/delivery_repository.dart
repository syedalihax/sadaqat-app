import 'package:decimal/decimal.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DeliveryCatalogItem {
  const DeliveryCatalogItem(this.id, this.name);
  final String id;
  final String name;
}

class DeliveryCatalog {
  const DeliveryCatalog({
    required this.customers,
    required this.vehicles,
    required this.items,
    required this.marks,
  });

  final List<DeliveryCatalogItem> customers;
  final List<DeliveryCatalogItem> vehicles;
  final List<DeliveryCatalogItem> items;
  final List<DeliveryCatalogItem> marks;
}

class DeliveryRate {
  const DeliveryRate({
    required this.id,
    required this.itemName,
    required this.unit,
    required this.rate,
  });

  final String id;
  final String itemName;
  final String unit;
  final Decimal rate;
}

class DeliveryEntryData {
  const DeliveryEntryData({
    required this.id,
    required this.date,
    required this.customer,
    required this.item,
    required this.vehicle,
    required this.loads,
    required this.quantity,
    required this.unit,
    required this.rate,
    required this.total,
  });

  final String id;
  final String date;
  final String customer;
  final String item;
  final String vehicle;
  final int loads;
  final Decimal quantity;
  final String unit;
  final Decimal rate;
  final Decimal total;
}

class DeliveryRepository {
  DeliveryRepository(this._client);

  final SupabaseClient _client;

  Future<DeliveryCatalog> fetchCatalog() async {
    final customers = await _client
        .from('customer_balances')
        .select('customer_id,name')
        .eq('is_active', true)
        .order('name');
    final vehicles = await _client
        .from('vehicles')
        .select('id,name')
        .eq('is_active', true)
        .order('name');
    final items = await _client
        .from('items')
        .select('id,name')
        .eq('is_active', true)
        .order('name');
    final marks = await _client
        .from('brick_marks')
        .select('name')
        .eq('is_active', true)
        .order('name');

    return DeliveryCatalog(
      customers: [
        for (final row in customers)
          DeliveryCatalogItem(
            row['customer_id'].toString(),
            row['name'].toString(),
          ),
      ],
      vehicles: [
        for (final row in vehicles)
          DeliveryCatalogItem(row['id'].toString(), row['name'].toString()),
      ],
      items: [
        for (final row in items)
          DeliveryCatalogItem(row['id'].toString(), row['name'].toString()),
      ],
      marks: [
        for (final row in marks)
          DeliveryCatalogItem(row['name'].toString(), row['name'].toString()),
      ],
    );
  }

  Future<void> addDelivery({
    required DateTime date,
    required String customerId,
    required String vehicleId,
    required String itemId,
    required int loads,
    required Decimal quantity,
    required String unit,
    required Decimal rate,
    required String mark,
    required String variant,
  }) async {
    await _client.from('deliveries').insert({
      'delivery_date':
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      'customer_id': customerId,
      'vehicle_id': vehicleId.isEmpty ? null : vehicleId,
      'item_id': itemId,
      'loads': loads,
      'quantity': quantity.toString(),
      'unit': unit,
      'rate': rate.toString(),
      'mark': mark.isEmpty ? null : mark,
      'variant': variant.isEmpty ? null : variant,
    });
  }

  Future<List<DeliveryEntryData>> fetchDeliveries() async {
    final rows = await _client
        .from('deliveries')
        .select(
          'id,delivery_date,loads,quantity,unit,rate,total,customers(name),items(name),vehicles(name)',
        )
        .isFilter('deleted_at', null)
        .order('delivery_date', ascending: false)
        .limit(100);
    return [
      for (final raw in rows)
        DeliveryEntryData(
          id: raw['id'].toString(),
          date: raw['delivery_date']?.toString() ?? '',
          customer: _relation(raw['customers']),
          item: _relation(raw['items']),
          vehicle: _relation(raw['vehicles']),
          loads: raw['loads'] as int? ?? 1,
          quantity: _decimal(raw['quantity']),
          unit: raw['unit']?.toString() ?? '',
          rate: _decimal(raw['rate']),
          total: _decimal(raw['total']),
        ),
    ];
  }

  Future<void> softDelete(String id) async {
    await _client
        .from('deliveries')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', id);
  }

  Future<List<DeliveryRate>> fetchRates() async {
    final rows = await _client
        .from('item_prices')
        .select('id,unit,rate,items(name)')
        .eq('is_active', true)
        .order('sort_order');
    return [
      for (final raw in rows)
        DeliveryRate(
          id: raw['id'].toString(),
          itemName: _relation(raw['items']),
          unit: raw['unit']?.toString() ?? '',
          rate: _decimal(raw['rate']),
        ),
    ];
  }

  Future<void> updateRate(String id, Decimal rate) async {
    await _client
        .from('item_prices')
        .update({
          'rate': rate.toString(),
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', id);
  }

  String _relation(dynamic value) {
    if (value is Map) return value['name']?.toString() ?? '';
    if (value is List && value.isNotEmpty && value.first is Map) {
      return (value.first as Map)['name']?.toString() ?? '';
    }
    return '';
  }

  Decimal _decimal(dynamic value) =>
      Decimal.tryParse(value?.toString() ?? '') ?? Decimal.zero;
}
