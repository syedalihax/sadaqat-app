import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sadaqat_app/features/offline_queue/data/offline_reference_data_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'stores reference data separately for each user and data type',
    () async {
      const channel = MethodChannel('test/reference_data');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final saved = <String, String>{};
      messenger.setMockMethodCallHandler(channel, (call) async {
        final arguments = Map<Object?, Object?>.from(call.arguments as Map);
        final userId = arguments['user_id']! as String;
        final key = arguments['key']! as String;
        final storageKey = '$userId:$key';
        if (call.method == 'load') return saved[storageKey];
        if (call.method == 'save') {
          saved[storageKey] = arguments['value']! as String;
        }
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final storage = OfflineReferenceDataStore(channel: channel);

      await storage.save(
        'user-1',
        'customers',
        jsonEncode({'name': 'Customer'}),
      );
      await storage.save(
        'user-1',
        'delivery_catalog',
        jsonEncode({'rate': '20.00'}),
      );
      await storage.save('user-2', 'customers', jsonEncode({'name': 'Other'}));

      expect(jsonDecode((await storage.load('user-1', 'customers'))!), {
        'name': 'Customer',
      });
      expect(jsonDecode((await storage.load('user-1', 'delivery_catalog'))!), {
        'rate': '20.00',
      });
      expect(jsonDecode((await storage.load('user-2', 'customers'))!), {
        'name': 'Other',
      });
    },
  );

  test('rejects invalid serialized reference data', () async {
    const channel = MethodChannel('test/reference_data_invalid');
    final store = OfflineReferenceDataStore(channel: channel);

    await expectLater(
      store.save('user-1', 'customers', 'not json'),
      throwsFormatException,
    );
  });
}
