import 'dart:convert';

import 'package:flutter/services.dart';

abstract interface class OfflineReferenceDataStorage {
  Future<String?> load(String userId, String key);

  Future<void> save(String userId, String key, String value);
}

class OfflineReferenceDataStore implements OfflineReferenceDataStorage {
  const OfflineReferenceDataStore({
    this.channel = const MethodChannel(
      'com.example.sadaqat_app/reference_data',
    ),
  });

  final MethodChannel channel;

  @override
  Future<String?> load(String userId, String key) async {
    final value = await channel.invokeMethod<String>('load', {
      'user_id': userId,
      'key': key,
    });
    if (value != null) jsonDecode(value);
    return value;
  }

  @override
  Future<void> save(String userId, String key, String value) async {
    jsonDecode(value);
    await channel.invokeMethod<void>('save', {
      'user_id': userId,
      'key': key,
      'value': value,
    });
  }
}
