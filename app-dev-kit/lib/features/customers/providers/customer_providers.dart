import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/customer.dart';
import '../data/customer_repository.dart';

final customerRepositoryProvider = Provider<CustomerRepository>(
  (ref) => CustomerRepository(Supabase.instance.client),
);

final customerListProvider = FutureProvider.autoDispose<List<CustomerSummary>>((
  ref,
) {
  return ref.watch(customerRepositoryProvider).fetchCustomers();
});

final archivedCustomerListProvider =
    FutureProvider.autoDispose<List<CustomerSummary>>((ref) {
      return ref.watch(customerRepositoryProvider).fetchArchivedCustomers();
    });

final customerProvider = FutureProvider.autoDispose
    .family<CustomerSummary?, String>((ref, id) {
      return ref.watch(customerRepositoryProvider).fetchCustomer(id);
    });

final customerDetailsProvider = FutureProvider.autoDispose
    .family<CustomerSummary?, String>((ref, id) {
      return ref.watch(customerRepositoryProvider).fetchCustomerDetails(id);
    });

final customerEntriesProvider = FutureProvider.autoDispose
    .family<List<CustomerAccountEntry>, String>((ref, id) {
      return ref.watch(customerRepositoryProvider).fetchAccountEntries(id);
    });
