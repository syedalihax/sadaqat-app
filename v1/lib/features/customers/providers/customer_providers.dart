import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/customer_balance.dart';
import '../data/customer_repository.dart';
import '../../offline_queue/providers/pending_entry_providers.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository(Supabase.instance.client);
});

final customerListSnapshotProvider =
    AsyncNotifierProvider<CustomerListNotifier, CustomerListSnapshot>(
      CustomerListNotifier.new,
      retry: (retryCount, error) => null,
    );

final activeCustomersProvider = FutureProvider<List<CustomerBalance>>(
  (ref) async =>
      (await ref.watch(customerListSnapshotProvider.future)).customers,
);

class CustomerListSnapshot {
  const CustomerListSnapshot({
    required this.customers,
    required this.updatedAt,
    required this.isCached,
  });

  final List<CustomerBalance> customers;
  final DateTime updatedAt;
  final bool isCached;

  factory CustomerListSnapshot.fromJson(String json) {
    final decoded = jsonDecode(json);
    if (decoded is! Map<String, dynamic> ||
        decoded['updated_at'] is! String ||
        decoded['customers'] is! List) {
      throw const FormatException('Invalid saved customer list.');
    }
    return CustomerListSnapshot(
      customers: (decoded['customers'] as List)
          .map((row) {
            final customer = Map<String, dynamic>.from(row as Map);
            return CustomerBalance.fromMap({
              'customer_id': customer['customer_id'],
              'name': customer['name'],
              'balance': '0',
            });
          })
          .toList(growable: false),
      updatedAt: DateTime.parse(decoded['updated_at'] as String).toLocal(),
      isCached: true,
    );
  }

  String toJson() => jsonEncode({
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'customers': customers
        .map((customer) => {'customer_id': customer.id, 'name': customer.name})
        .toList(),
  });
}

class CustomerListNotifier extends AsyncNotifier<CustomerListSnapshot> {
  Future<bool>? _refreshFuture;

  @override
  Future<CustomerListSnapshot> build() async {
    final userId = _currentUserId;
    final storage = ref.watch(offlineReferenceDataStorageProvider);
    final saved = await storage.load(userId, 'customers');
    if (saved != null) {
      return CustomerListSnapshot.fromJson(saved);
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
      final snapshot = await _fetchAndSave(_currentUserId);
      if (ref.mounted) state = AsyncData(snapshot);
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

  Future<CustomerListSnapshot> _fetchAndSave(String userId) async {
    final customers = await ref
        .read(customerRepositoryProvider)
        .fetchActiveCustomers()
        .timeout(const Duration(seconds: 10));
    final snapshot = CustomerListSnapshot(
      customers: customers,
      updatedAt: DateTime.now(),
      isCached: false,
    );
    await ref
        .read(offlineReferenceDataStorageProvider)
        .save(userId, 'customers', snapshot.toJson());
    return snapshot;
  }

  String get _currentUserId {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('A signed-in user is required to load customers.');
    }
    return userId;
  }
}
