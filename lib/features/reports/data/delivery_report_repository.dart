import 'package:supabase_flutter/supabase_flutter.dart';

import 'delivery_report.dart';

class DeliveryReportRepository {
  const DeliveryReportRepository(this._client);

  final SupabaseClient _client;

  Future<DeliveryReport> fetch(DeliveryReportPeriod period) async {
    if (!period.isValid) {
      throw ArgumentError.value(period, 'period', 'Invalid report date range.');
    }

    final response = await _client.rpc(
      'delivery_report_for_date_range',
      params: {
        'p_start_date': _dateOnly(period.startDate),
        'p_end_date': _dateOnly(period.endDate),
      },
    );
    if (response is! Map) {
      throw const FormatException('Invalid delivery report response.');
    }

    return DeliveryReport.fromMap(Map<String, dynamic>.from(response));
  }

  String _dateOnly(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}
