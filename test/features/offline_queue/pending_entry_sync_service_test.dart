import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sadaqat_app/features/offline_queue/data/pending_entry.dart';
import 'package:sadaqat_app/features/offline_queue/data/pending_entry_store.dart';
import 'package:sadaqat_app/features/offline_queue/data/pending_entry_sync_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'fake_pending_entry_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('pending entries round-trip without changing money precision', () {
    final entry = PendingEntry(
      id: 'delivery-1',
      type: PendingEntryType.delivery,
      createdBy: 'user-1',
      queuedAt: DateTime.utc(2026, 12, 12),
      payload: {'id': 'delivery-1', 'rate': '1234.50'},
    );

    final decoded = PendingEntry.fromMap(entry.toMap());

    expect(decoded.id, entry.id);
    expect(decoded.type, PendingEntryType.delivery);
    expect(decoded.createdBy, entry.createdBy);
    expect(decoded.payload['rate'], '1234.50');
    expect(decoded.queuedAt, entry.queuedAt);
  });

  test('rejects a saved payload with an identifier mismatch', () {
    expect(
      () => PendingEntry.fromMap({
        'id': 'entry-1',
        'type': 'payment',
        'created_by': 'user-1',
        'queued_at': DateTime.utc(2026).toIso8601String(),
        'payload': {'id': 'different-id'},
      }),
      throwsFormatException,
    );
  });

  test(
    'uses the Android channel to add, load and remove saved entries',
    () async {
      const channel = MethodChannel('test/pending_queue');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final stored = <Map<String, dynamic>>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'load':
            return jsonEncode(stored);
          case 'add':
            final arguments = Map<Object?, Object?>.from(call.arguments as Map);
            final entry = Map<String, dynamic>.from(
              jsonDecode(arguments['entry']! as String) as Map,
            );
            if (!stored.any((saved) => saved['id'] == entry['id'])) {
              stored.add(entry);
            }
            return true;
          case 'remove':
            final arguments = Map<Object?, Object?>.from(call.arguments as Map);
            stored.removeWhere((entry) => entry['id'] == arguments['id']);
            return true;
        }
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final storage = PendingEntryStore(channel: channel);
      final entry = _entry();

      await storage.add(entry);
      await storage.add(entry);

      expect((await storage.load()).map((value) => value.id), ['entry-1']);
      await storage.remove(entry.id);
      expect(await storage.load(), isEmpty);
    },
  );

  test(
    'sync retries with the same ID and removes only after success',
    () async {
      final storage = FakePendingEntryStorage()..entries.add(_entry());
      final syncedIds = <String>[];
      var shouldFail = true;
      final service = _service(
        storage,
        syncDelivery: (payload) async {
          syncedIds.add(payload['id']! as String);
          if (shouldFail) throw TimeoutException('network timeout');
        },
      );

      final firstAttempt = await service.syncPending();
      expect(firstAttempt.pendingCount, 1);
      expect(storage.entries.single.id, 'entry-1');

      shouldFail = false;
      final secondAttempt = await service.syncPending();
      expect(secondAttempt.syncedCount, 1);
      expect(secondAttempt.pendingCount, 0);
      expect(storage.entries, isEmpty);
      expect(syncedIds, ['entry-1', 'entry-1']);
    },
  );

  test('syncs a queued payment through the payment writer', () async {
    final storage = FakePendingEntryStorage()
      ..entries.add(
        PendingEntry(
          id: 'payment-1',
          type: PendingEntryType.payment,
          createdBy: 'user-1',
          queuedAt: DateTime.utc(2026, 12, 12),
          payload: {'id': 'payment-1', 'amount': '2500.00'},
        ),
      );
    Map<String, dynamic>? syncedPayment;
    final service = PendingEntrySyncService(
      storage: storage,
      currentUserId: () => 'user-1',
      syncDelivery: (_) async {},
      syncPayment: (payload) async {
        syncedPayment = payload;
      },
    );

    final result = await service.syncPending();

    expect(result.syncedCount, 1);
    expect(syncedPayment?['id'], 'payment-1');
    expect(syncedPayment?['amount'], '2500.00');
    expect(storage.entries, isEmpty);
  });

  test('does not send an entry under a different signed-in user', () async {
    final storage = FakePendingEntryStorage()..entries.add(_entry());
    var sent = false;
    final service = _service(
      storage,
      userId: 'another-user',
      syncDelivery: (_) async {
        sent = true;
      },
    );

    final result = await service.syncPending();

    expect(sent, isFalse);
    expect(result.pendingCount, 1);
    expect(storage.entries, hasLength(1));
  });

  test('keeps entries when the server rejects their data', () async {
    final storage = FakePendingEntryStorage()..entries.add(_entry());
    final service = _service(
      storage,
      syncDelivery: (_) async {
        throw const PostgrestException(message: 'Invalid delivery.');
      },
    );

    final result = await service.syncPending();

    expect(result.pendingCount, 1);
    expect(
      result.message,
      'Could not sync an entry. It is still saved on this phone.',
    );
    expect(storage.entries, hasLength(1));
  });
}

PendingEntry _entry() => PendingEntry(
  id: 'entry-1',
  type: PendingEntryType.delivery,
  createdBy: 'user-1',
  queuedAt: DateTime.utc(2026, 12, 12),
  payload: {'id': 'entry-1', 'rate': '1234.50'},
);

PendingEntrySyncService _service(
  FakePendingEntryStorage storage, {
  String? userId = 'user-1',
  Future<void> Function(Map<String, dynamic> payload)? syncDelivery,
}) => PendingEntrySyncService(
  storage: storage,
  currentUserId: () => userId,
  syncDelivery: syncDelivery ?? (_) async {},
  syncPayment: (_) async {},
);
