import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/customer_balance.dart';
import '../data/customer_repository.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository(Supabase.instance.client);
});

final activeCustomersProvider = FutureProvider<List<CustomerBalance>>(
  (ref) => ref.watch(customerRepositoryProvider).fetchActiveCustomers(),
  retry: (retryCount, error) => null,
);
