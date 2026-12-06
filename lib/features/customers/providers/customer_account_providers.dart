import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/customer_account.dart';
import '../data/customer_account_repository.dart';

final customerAccountRepositoryProvider = Provider<CustomerAccountRepository>((
  ref,
) {
  return CustomerAccountRepository(Supabase.instance.client);
});

final customerAccountProvider = FutureProvider.family<CustomerAccount, String>((
  ref,
  customerId,
) {
  return ref.watch(customerAccountRepositoryProvider).fetchAccount(customerId);
}, retry: (retryCount, error) => null);
