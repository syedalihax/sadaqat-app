import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/delivery_report.dart';
import '../data/delivery_report_repository.dart';

final deliveryReportRepositoryProvider = Provider<DeliveryReportRepository>(
  (ref) => DeliveryReportRepository(Supabase.instance.client),
);

final deliveryReportProvider =
    FutureProvider.family<DeliveryReport, DeliveryReportPeriod>(
      (ref, period) =>
          ref.watch(deliveryReportRepositoryProvider).fetch(period),
      retry: (retryCount, error) => null,
    );
