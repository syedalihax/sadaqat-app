import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/delivery_catalog.dart';
import '../data/delivery_repository.dart';
import '../../offline_queue/providers/pending_entry_providers.dart';

final deliveryRepositoryProvider = Provider<DeliveryRepository>((ref) {
  return DeliveryRepository(Supabase.instance.client);
});

final deliveryCatalogProvider = FutureProvider<DeliveryCatalog>(
  (ref) => ref.watch(deliveryRepositoryProvider).fetchCatalog(),
  retry: (retryCount, error) => null,
);

final cachedDeliveryCatalogProvider =
    AsyncNotifierProvider<CachedDeliveryCatalogNotifier, CachedDeliveryCatalog>(
      CachedDeliveryCatalogNotifier.new,
      retry: (retryCount, error) => null,
    );

class CachedDeliveryCatalog {
  const CachedDeliveryCatalog({
    required this.catalog,
    required this.updatedAt,
    required this.isCached,
  });

  final DeliveryCatalog catalog;
  final DateTime updatedAt;
  final bool isCached;

  factory CachedDeliveryCatalog.fromJson(String json) {
    final decoded = jsonDecode(json);
    if (decoded is! Map<String, dynamic> ||
        decoded['updated_at'] is! String ||
        decoded['catalog'] is! Map) {
      throw const FormatException('Invalid saved delivery options.');
    }
    return CachedDeliveryCatalog(
      catalog: DeliveryCatalog.fromJson(jsonEncode(decoded['catalog'])),
      updatedAt: DateTime.parse(decoded['updated_at'] as String).toLocal(),
      isCached: true,
    );
  }

  String toJson() => jsonEncode({
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'catalog': jsonDecode(catalog.toJson()),
  });
}

class CachedDeliveryCatalogNotifier
    extends AsyncNotifier<CachedDeliveryCatalog> {
  Future<bool>? _refreshFuture;

  @override
  Future<CachedDeliveryCatalog> build() async {
    final userId = _currentUserId;
    final saved = await ref
        .watch(offlineReferenceDataStorageProvider)
        .load(userId, 'delivery_catalog');
    if (saved != null) {
      return CachedDeliveryCatalog.fromJson(saved);
    }
    return _fetchAndSave(userId);
  }

  Future<bool> refresh() async {
    final activeRefresh = _refreshFuture;
    if (activeRefresh != null) return activeRefresh;
    final refreshFuture = _performRefresh();
    _refreshFuture = refreshFuture;
    try {
      return await refreshFuture;
    } finally {
      _refreshFuture = null;
    }
  }

  Future<bool> _performRefresh() async {
    try {
      final catalog = await _fetchAndSave(_currentUserId);
      if (ref.mounted) state = AsyncData(catalog);
      return true;
    } catch (error, stackTrace) {
      if (error is! TimeoutException &&
          error is! SocketException &&
          error is! PlatformException &&
          error is! AuthRetryableFetchException &&
          error is! PostgrestException &&
          error is! FormatException) {
        rethrow;
      }
      if (ref.mounted && state.asData == null) {
        state = AsyncError(error, stackTrace);
      }
      return false;
    }
  }

  Future<CachedDeliveryCatalog> _fetchAndSave(String userId) async {
    final catalog = await ref
        .read(deliveryRepositoryProvider)
        .fetchCatalog()
        .timeout(const Duration(seconds: 10));
    final snapshot = CachedDeliveryCatalog(
      catalog: catalog,
      updatedAt: DateTime.now(),
      isCached: false,
    );
    await ref
        .read(offlineReferenceDataStorageProvider)
        .save(userId, 'delivery_catalog', snapshot.toJson());
    return snapshot;
  }

  String get _currentUserId {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError(
        'A signed-in user is required to load delivery options.',
      );
    }
    return userId;
  }
}

final currentUserRoleProvider = FutureProvider<String>(
  (ref) => ref.watch(deliveryRepositoryProvider).fetchCurrentUserRole(),
  retry: (retryCount, error) => null,
);
