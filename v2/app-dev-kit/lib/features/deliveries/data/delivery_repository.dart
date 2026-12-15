import 'package:decimal/decimal.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DeliveryCatalogItem {
  const DeliveryCatalogItem({
    required this.id,
    required this.name,
    required this.defaultUnit,
    required this.defaultRate,
  });

  final String id;
  final String name;
  final String defaultUnit;
  final Decimal defaultRate;
}

class DeliveryCatalogOption {
  const DeliveryCatalogOption(this.id, this.name);

  final String id;
  final String name;
}

class DeliveryCatalog {
  const DeliveryCatalog({
    required this.customers,
    required this.vehicles,
    required this.projects,
    required this.items,
    required this.marks,
    required this.rates,
  });

  final List<DeliveryCatalogOption> customers;
  final List<DeliveryCatalogOption> vehicles;
  final List<DeliveryCatalogOption> projects;
  final List<DeliveryCatalogItem> items;
  final List<DeliveryCatalogOption> marks;
  final List<DeliveryRate> rates;
}

class DeliveryRate {
  const DeliveryRate({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.unit,
    required this.rate,
  });

  final String id;
  final String itemId;
  final String itemName;
  final String unit;
  final Decimal rate;
}

DeliveryRate? prefilledDeliveryRate(
  DeliveryCatalogItem item,
  List<DeliveryRate> rates,
) {
  for (final rate in rates) {
    if (rate.itemId == item.id && rate.unit == item.defaultUnit) return rate;
  }
  for (final rate in rates) {
    if (rate.itemId == item.id) return rate;
  }
  return null;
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
    final projects = await _client
        .from('projects')
        .select('id,name')
        .eq('is_active', true)
        .isFilter('deleted_at', null)
        .order('name');
    final items = await _client
        .from('items')
        .select('id,name,default_unit,default_rate')
        .eq('is_active', true)
        .order('name');
    final marks = await _client
        .from('brick_marks')
        .select('name')
        .eq('is_active', true)
        .order('name');
    final prices = await _client
        .from('item_prices')
        .select('id,item_id,unit,rate,items(name)')
        .eq('is_active', true)
        .order('sort_order');

    return DeliveryCatalog(
      customers: [
        for (final row in customers)
          DeliveryCatalogOption(
            row['customer_id'].toString(),
            row['name'].toString(),
          ),
      ],
      vehicles: [
        for (final row in vehicles)
          DeliveryCatalogOption(row['id'].toString(), row['name'].toString()),
      ],
      projects: [
        for (final row in projects)
          DeliveryCatalogOption(row['id'].toString(), row['name'].toString()),
      ],
      items: [
        for (final row in items)
          DeliveryCatalogItem(
            id: row['id'].toString(),
            name: row['name'].toString(),
            defaultUnit: row['default_unit']?.toString() ?? 'unit',
            defaultRate: _decimal(row['default_rate']),
          ),
      ],
      marks: [
        for (final row in marks)
          DeliveryCatalogOption(row['name'].toString(), row['name'].toString()),
      ],
      rates: [
        for (final row in prices)
          DeliveryRate(
            id: row['id'].toString(),
            itemId: row['item_id'].toString(),
            itemName: _relation(row['items']),
            unit: row['unit']?.toString() ?? '',
            rate: _decimal(row['rate']),
          ),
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
    String? projectId,
  }) async {
    await _client.from('deliveries').insert({
      'delivery_date':
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      'customer_id': customerId,
      'vehicle_id': vehicleId.isEmpty ? null : vehicleId,
      'project_id': projectId,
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
          itemId: raw['item_id'].toString(),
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
