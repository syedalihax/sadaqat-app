import 'dart:convert';

import 'package:decimal/decimal.dart';

import '../../../core/money.dart';

class DeliveryItem {
  const DeliveryItem({
    required this.id,
    required this.name,
    required this.kind,
    required this.isActive,
  });

  final String id;
  final String name;
  final String kind;
  final bool isActive;

  factory DeliveryItem.fromMap(Map<String, dynamic> row) {
    final id = row['id'];
    final name = row['name'];
    final kind = row['kind'];
    final isActive = row['is_active'];
    if (id is! String ||
        name is! String ||
        kind is! String ||
        isActive is! bool) {
      throw const FormatException('Invalid item row.');
    }

    return DeliveryItem(id: id, name: name, kind: kind, isActive: isActive);
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'kind': kind,
    'is_active': isActive,
  };
}

class ItemPrice {
  const ItemPrice({
    required this.id,
    required this.itemId,
    required this.unit,
    required this.rate,
    required this.asksQuantity,
    required this.sortOrder,
    required this.isActive,
    this.rediPerUnit,
  });

  final String id;
  final String itemId;
  final String unit;
  final Decimal rate;
  final bool asksQuantity;
  final int sortOrder;
  final bool isActive;
  final Decimal? rediPerUnit;

  factory ItemPrice.fromMap(Map<String, dynamic> row) {
    final id = row['id'];
    final itemId = row['item_id'];
    final unit = row['unit'];
    final rate = row['rate'];
    final asksQuantity = row['asks_quantity'];
    final sortOrder = row['sort_order'];
    final isActive = row['is_active'];
    final rediPerUnit = row['redi_per_unit'];
    if (id is! String ||
        itemId is! String ||
        unit is! String ||
        rate == null ||
        asksQuantity is! bool ||
        sortOrder is! num ||
        isActive is! bool) {
      throw const FormatException('Invalid item price row.');
    }
    if (rediPerUnit != null && rediPerUnit is! num) {
      throw const FormatException('Invalid redi-per-unit value.');
    }

    return ItemPrice(
      id: id,
      itemId: itemId,
      unit: unit,
      rate: parseMoney(rate),
      asksQuantity: asksQuantity,
      sortOrder: sortOrder.toInt(),
      isActive: isActive,
      rediPerUnit: rediPerUnit == null ? null : parseMoney(rediPerUnit),
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'item_id': itemId,
    'unit': unit,
    'rate': rate.toString(),
    'asks_quantity': asksQuantity,
    'sort_order': sortOrder,
    'is_active': isActive,
    'redi_per_unit': rediPerUnit?.toString(),
  };
}

class DeliveryVehicle {
  const DeliveryVehicle({required this.id, required this.name});

  final String id;
  final String name;

  factory DeliveryVehicle.fromMap(Map<String, dynamic> row) {
    final id = row['id'];
    final name = row['name'];
    if (id is! String || name is! String) {
      throw const FormatException('Invalid vehicle row.');
    }
    return DeliveryVehicle(id: id, name: name);
  }

  Map<String, Object?> toMap() => {'id': id, 'name': name};
}

class BrickMark {
  const BrickMark({
    required this.id,
    required this.name,
    required this.isActive,
  });

  final String id;
  final String name;
  final bool isActive;

  factory BrickMark.fromMap(Map<String, dynamic> row) {
    final id = row['id'];
    final name = row['name'];
    final isActive = row['is_active'];
    if (id is! String || name is! String || isActive is! bool) {
      throw const FormatException('Invalid brick mark row.');
    }
    return BrickMark(id: id, name: name, isActive: isActive);
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'is_active': isActive,
  };
}

class DeliveryCatalog {
  const DeliveryCatalog({
    required this.items,
    required this.prices,
    required this.vehicles,
    required this.brickMarks,
  });

  final List<DeliveryItem> items;
  final List<ItemPrice> prices;
  final List<DeliveryVehicle> vehicles;
  final List<BrickMark> brickMarks;

  factory DeliveryCatalog.fromJson(String json) {
    final decoded = jsonDecode(json);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid saved delivery options.');
    }
    List<T> parseRows<T>(String key, T Function(Map<String, dynamic>) parse) {
      final rows = decoded[key];
      if (rows is! List) {
        throw const FormatException('Invalid saved delivery options.');
      }
      return rows
          .map((row) => parse(Map<String, dynamic>.from(row as Map)))
          .toList(growable: false);
    }

    return DeliveryCatalog(
      items: parseRows('items', DeliveryItem.fromMap),
      prices: parseRows('prices', ItemPrice.fromMap),
      vehicles: parseRows('vehicles', DeliveryVehicle.fromMap),
      brickMarks: parseRows('brick_marks', BrickMark.fromMap),
    );
  }

  String toJson() => jsonEncode({
    'items': items.map((item) => item.toMap()).toList(),
    'prices': prices.map((price) => price.toMap()).toList(),
    'vehicles': vehicles.map((vehicle) => vehicle.toMap()).toList(),
    'brick_marks': brickMarks.map((mark) => mark.toMap()).toList(),
  });
}
