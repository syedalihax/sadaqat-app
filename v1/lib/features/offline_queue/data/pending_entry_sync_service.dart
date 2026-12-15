import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthException, AuthRetryableFetchException, PostgrestException;

import 'pending_entry.dart';
import 'pending_entry_store.dart';

class PendingEntrySyncResult {
  const PendingEntrySyncResult({
    required this.syncedCount,
    required this.pendingCount,
    this.message,
  });

  final int syncedCount;
  final int pendingCount;
  final String? message;
}

class PendingEntrySyncService {
  const PendingEntrySyncService({
    required this.storage,
    required this.currentUserId,
    required this.syncDelivery,
    required this.syncPayment,
  });

  final PendingEntryStorage storage;
  final String? Function() currentUserId;
  final Future<void> Function(Map<String, dynamic> payload) syncDelivery;
  final Future<void> Function(Map<String, dynamic> payload) syncPayment;

  Future<int> pendingCount() async => (await storage.load()).length;

  Future<PendingEntrySyncResult> syncPending() async {
    final entries = await storage.load();
    if (entries.isEmpty) {
      return const PendingEntrySyncResult(syncedCount: 0, pendingCount: 0);
    }

    final userId = currentUserId();
    if (userId == null) {
      return PendingEntrySyncResult(
        syncedCount: 0,
        pendingCount: entries.length,
        message: 'Sign in with the account that saved these entries.',
      );
    }

    var syncedCount = 0;
    for (final entry in entries) {
      if (entry.createdBy != userId) {
        return PendingEntrySyncResult(
          syncedCount: syncedCount,
          pendingCount: entries.length - syncedCount,
          message: 'Sign in with the account that saved these entries.',
        );
      }

      try {
        if (entry.type == PendingEntryType.delivery) {
          await syncDelivery(entry.payload);
        } else {
          await syncPayment(entry.payload);
        }
        await storage.remove(entry.id);
        syncedCount++;
      } on AuthRetryableFetchException {
        return _offlineResult(syncedCount, entries.length);
      } on SocketException {
        return _offlineResult(syncedCount, entries.length);
      } on TimeoutException {
        return _offlineResult(syncedCount, entries.length);
      } on AuthException {
        return PendingEntrySyncResult(
          syncedCount: syncedCount,
          pendingCount: entries.length - syncedCount,
          message: 'Sign in with the account that saved these entries.',
        );
      } on PostgrestException {
        return PendingEntrySyncResult(
          syncedCount: syncedCount,
          pendingCount: entries.length - syncedCount,
          message: 'Could not sync an entry. It is still saved on this phone.',
        );
      } on FormatException {
        return PendingEntrySyncResult(
          syncedCount: syncedCount,
          pendingCount: entries.length - syncedCount,
          message: 'A saved entry is invalid. It is still saved on this phone.',
        );
      } on PlatformException {
        return PendingEntrySyncResult(
          syncedCount: syncedCount,
          pendingCount: entries.length - syncedCount,
          message: 'Could not update the saved queue. Try again.',
        );
      }
    }

    return PendingEntrySyncResult(syncedCount: syncedCount, pendingCount: 0);
  }

  PendingEntrySyncResult _offlineResult(int syncedCount, int totalCount) =>
      PendingEntrySyncResult(
        syncedCount: syncedCount,
        pendingCount: totalCount - syncedCount,
        message: 'No internet connection. Your entries are still saved here.',
      );
}
