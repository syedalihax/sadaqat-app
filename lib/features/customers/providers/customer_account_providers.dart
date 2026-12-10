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

final removedCustomerDeliveriesProvider =
    FutureProvider.family<List<CustomerAccountDelivery>, String>((
      ref,
      customerId,
    ) {
      return ref
          .watch(customerAccountRepositoryProvider)
          .fetchRemovedDeliveries(customerId);
    }, retry: (retryCount, error) => null);

final customerAccountDateRangeProvider =
    FutureProvider.family<CustomerAccount, CustomerAccountDateRange>((
      ref,
      dateRange,
    ) {
      return ref
          .watch(customerAccountRepositoryProvider)
          .fetchAccount(
            dateRange.customerId,
            startDate: dateRange.startDate,
            endDate: dateRange.endDate,
          );
    }, retry: (retryCount, error) => null);
