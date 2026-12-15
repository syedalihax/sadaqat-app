import 'package:flutter/services.dart';
import 'package:sadaqat_app/features/offline_queue/data/pending_entry.dart';
import 'package:sadaqat_app/features/offline_queue/data/pending_entry_store.dart';

class FakePendingEntryStorage implements PendingEntryStorage {
  final List<PendingEntry> entries = [];
  bool failToAdd = false;

  @override
  Future<List<PendingEntry>> load() async => List.of(entries);

  @override
  Future<void> add(PendingEntry entry) async {
    if (failToAdd) {
      throw PlatformException(code: 'storage_failed');
    }
    if (!entries.any((existing) => existing.id == entry.id)) {
      entries.add(entry);
    }
  }

  @override
  Future<void> remove(String id) async {
    entries.removeWhere((entry) => entry.id == id);
  }
}
