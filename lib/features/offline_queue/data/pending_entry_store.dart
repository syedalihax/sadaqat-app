import 'dart:convert';

import 'package:flutter/services.dart';

import 'pending_entry.dart';

abstract interface class PendingEntryStorage {
  Future<List<PendingEntry>> load();

  Future<void> add(PendingEntry entry);

  Future<void> remove(String id);
}

class PendingEntryStore implements PendingEntryStorage {
  const PendingEntryStore({
    this.channel = const MethodChannel('com.example.sadaqat_app/pending_queue'),
  });

  final MethodChannel channel;

  @override
  Future<List<PendingEntry>> load() async {
    final json = await channel.invokeMethod<String>('load');
    if (json == null) {
      throw const FormatException('Saved entries could not be read.');
    }
    final decoded = jsonDecode(json);
    if (decoded is! List) {
      throw const FormatException('Saved entries are in an invalid format.');
    }
    return decoded.map(PendingEntry.fromMap).toList(growable: false);
  }

  @override
  Future<void> add(PendingEntry entry) async {
    await channel.invokeMethod<void>('add', {
      'entry': jsonEncode(entry.toMap()),
    });
  }

  @override
  Future<void> remove(String id) async {
    await channel.invokeMethod<void>('remove', {'id': id});
  }
}
