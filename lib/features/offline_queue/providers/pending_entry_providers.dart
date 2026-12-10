import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../payments/providers/payment_providers.dart';
import '../data/offline_reference_data_store.dart';
import '../data/pending_entry_store.dart';
import '../data/pending_entry_sync_service.dart';

final pendingEntryStorageProvider = Provider<PendingEntryStorage>(
  (ref) => const PendingEntryStore(),
);

final offlineReferenceDataStorageProvider =
    Provider<OfflineReferenceDataStorage>(
      (ref) => const OfflineReferenceDataStore(),
    );

final pendingEntryCountProvider = FutureProvider<int>(
  (ref) async => (await ref.watch(pendingEntryStorageProvider).load()).length,
);

final pendingEntryUserIdProvider = Provider<String?>(
  (ref) => Supabase.instance.client.auth.currentUser?.id,
);

final pendingEntrySyncServiceProvider = Provider<PendingEntrySyncService>((
  ref,
) {
  return PendingEntrySyncService(
    storage: ref.watch(pendingEntryStorageProvider),
    currentUserId: () => Supabase.instance.client.auth.currentUser?.id,
    syncDelivery: (payload) async {
      await Supabase.instance.client
          .from('deliveries')
          .upsert(payload, onConflict: 'id', ignoreDuplicates: true);
    },
    syncPayment: (payload) async {
      await ref
          .read(paymentRepositoryProvider)
          .savePaymentFromPayload(payload);
    },
  );
});
