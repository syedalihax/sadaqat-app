import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/home_dashboard.dart';
import '../data/home_repository.dart';

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => HomeRepository(Supabase.instance.client),
);

final homeDisplayNameProvider = FutureProvider.autoDispose<String?>((ref) {
  return ref.watch(homeRepositoryProvider).fetchDisplayName();
});

final homeDashboardProvider = FutureProvider.autoDispose<HomeDashboardSummary>((
  ref,
) {
  return ref.watch(homeRepositoryProvider).fetchSummary(DateTime.now());
});

final homeEntriesProvider = FutureProvider.autoDispose<List<HomeEntry>>((ref) {
  return ref.watch(homeRepositoryProvider).fetchTodayEntries(DateTime.now());
});
