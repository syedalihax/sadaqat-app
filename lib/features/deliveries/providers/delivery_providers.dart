import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/delivery_catalog.dart';
import '../data/delivery_repository.dart';

final deliveryRepositoryProvider = Provider<DeliveryRepository>((ref) {
  return DeliveryRepository(Supabase.instance.client);
});

final deliveryCatalogProvider = FutureProvider<DeliveryCatalog>(
  (ref) => ref.watch(deliveryRepositoryProvider).fetchCatalog(),
  retry: (retryCount, error) => null,
);

final currentUserRoleProvider = FutureProvider<String>(
  (ref) => ref.watch(deliveryRepositoryProvider).fetchCurrentUserRole(),
  retry: (retryCount, error) => null,
);
