import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/delivery_repository.dart';

final deliveryRepositoryProvider = Provider<DeliveryRepository>(
  (ref) => DeliveryRepository(Supabase.instance.client),
);

final deliveryCatalogProvider = FutureProvider.autoDispose<DeliveryCatalog>((
  ref,
) {
  return ref.watch(deliveryRepositoryProvider).fetchCatalog();
});

final deliveryListProvider =
    FutureProvider.autoDispose<List<DeliveryEntryData>>((ref) {
      return ref.watch(deliveryRepositoryProvider).fetchDeliveries();
    });

final deliveryRateListProvider = FutureProvider.autoDispose<List<DeliveryRate>>(
  (ref) {
    return ref.watch(deliveryRepositoryProvider).fetchRates();
  },
);
