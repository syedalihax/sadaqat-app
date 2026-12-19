import 'dart:io';
import 'dart:ui' as ui;

import 'package:image/image.dart' as img;

import 'package:decimal/decimal.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/business_dates.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../../../core/widgets/stitch_header.dart';

class CustomerBillScreen extends StatefulWidget {
  const CustomerBillScreen({super.key, required this.customerId});

  final String customerId;

  @override
  State<CustomerBillScreen> createState() => _CustomerBillScreenState();
}

class _CustomerBillScreenState extends State<CustomerBillScreen> {
  static const int _billRecordLimit = 15;

  DateTime _from = clampToBusinessDate(
    DateTime.now().subtract(const Duration(days: 30)),
  );
  DateTime _to = businessToday;
  bool _isSharing = false;
  bool _includeOldBalance = false;
  Map<String, dynamic>? _captureData;
  List<GlobalKey> _captureKeys = const [];

  Future<void> _shareBill() async {
    setState(() => _isSharing = true);
    try {
      final preview = await _previewData();
      final deliveries =
          (preview['deliveries'] as List<Map<String, dynamic>>?) ??
          const <Map<String, dynamic>>[];
      final pageCount = deliveries.isEmpty
          ? 1
          : (deliveries.length / _billRecordLimit).ceil();

      setState(() {
        _captureData = preview;
        _captureKeys = List<GlobalKey>.generate(pageCount, (_) => GlobalKey());
      });
      await WidgetsBinding.instance.endOfFrame;
      await WidgetsBinding.instance.endOfFrame;

      final openingBalance = _includeOldBalance
          ? await _openingBalance()
          : Decimal.zero;
      final captureData = Map<String, dynamic>.from(preview)
        ..['openingBalance'] = openingBalance;

      setState(() => _captureData = captureData);
      await WidgetsBinding.instance.endOfFrame;

      final tempDir = await getTemporaryDirectory();
      final files = <XFile>[];

      for (var index = 0; index < _captureKeys.length; index++) {
        final boundary =
            _captureKeys[index].currentContext?.findRenderObject()
                as RenderRepaintBoundary?;
        if (boundary == null) {
          throw Exception('Bill page ${index + 1} render nahi hua');
        }

        final image = await boundary.toImage(pixelRatio: 3);
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        if (byteData == null) {
          throw Exception('Bill image encode nahi hui');
        }

        final png = img.decodePng(byteData.buffer.asUint8List());
        if (png == null) {
          throw Exception('Bill PNG decode nahi hui');
        }
        final jpg = img.encodeJpg(png, quality: 92);
        final file = File('${tempDir.path}/sadaqat-bill-${index + 1}.jpg');
        await file.writeAsBytes(jpg, flush: true);
        files.add(XFile(file.path, mimeType: 'image/jpeg'));
      }

      await SharePlus.instance.share(
        ShareParams(files: files, subject: 'Customer Bill'),
      );

      final customerRow = await Supabase.instance.client
          .from('customers')
          .select('name')
          .eq('id', widget.customerId)
          .maybeSingle();
      if (!mounted) return;
      final name = customerRow?['name']?.toString() ?? 'Customer';
      final period = '${_date(_from)} تا ${_date(_to)}';
      final encodedName = Uri.encodeQueryComponent(name);
      final encodedPeriod = Uri.encodeQueryComponent(period);
      context.go(
        '/bills/complete/${widget.customerId}'
        '?name=$encodedName&period=$encodedPeriod',
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bill image share nahi ho saki: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSharing = false;
          _captureData = null;
          _captureKeys = const [];
        });
      }
    }
  }

  String _date(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

  Future<List<Map<String, dynamic>>> _deliveries() async {
    final rows = await Supabase.instance.client
        .from('deliveries')
        .select('delivery_date,loads,quantity,unit,rate,total,items(name)')
        .eq('customer_id', widget.customerId)
        .gte('delivery_date', _date(_from))
        .lte('delivery_date', _date(_to))
        .isFilter('deleted_at', null)
        .order('delivery_date');
    return [for (final row in rows) Map<String, dynamic>.from(row as Map)];
  }

  Future<List<Map<String, dynamic>>> _payments() async {
    final rows = await Supabase.instance.client
        .from('payments')
        .select('payment_date,amount,method,notes')
        .eq('customer_id', widget.customerId)
        .gte('payment_date', _date(_from))
        .lte('payment_date', _date(_to))
        .isFilter('deleted_at', null)
        .order('payment_date');
    return [for (final row in rows) Map<String, dynamic>.from(row as Map)];
  }

  Future<Decimal> _openingBalance() async {
    final before = _date(_from.subtract(const Duration(days: 1)));

    final deliveryRows = await Supabase.instance.client
        .from('deliveries')
        .select('total')
        .eq('customer_id', widget.customerId)
        .lte('delivery_date', before)
        .isFilter('deleted_at', null);
    final paymentRows = await Supabase.instance.client
        .from('payments')
        .select('amount')
        .eq('customer_id', widget.customerId)
        .lte('payment_date', before)
        .isFilter('deleted_at', null);

    final oldDeliveries = deliveryRows.fold<Decimal>(
      Decimal.zero,
      (sum, row) =>
          sum +
          (Decimal.tryParse(row['total']?.toString() ?? '') ?? Decimal.zero),
    );
    final oldPayments = paymentRows.fold<Decimal>(
      Decimal.zero,
      (sum, row) =>
          sum +
          (Decimal.tryParse(row['amount']?.toString() ?? '') ?? Decimal.zero),
    );
    return oldDeliveries - oldPayments;
  }

  Future<Map<String, dynamic>> _previewData() async {
    final customerRow = await Supabase.instance.client
        .from('customers')
        .select('name,phone,address')
        .eq('id', widget.customerId)
        .maybeSingle();
    final deliveries = await _deliveries();
    final payments = await _payments();
    return {
      'customer': Map<String, dynamic>.from(customerRow ?? const {}),
      'deliveries': deliveries,
      'payments': payments,
    };
  }

  void _setPeriod(DateTime from, DateTime to) {
    setState(() {
      _from = clampToBusinessDate(from);
      _to = clampToBusinessDate(to);
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final captureData = _captureData;

    return Directionality(
      textDirection: ui.TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: Stack(
          children: [
            SafeArea(
              top: false,
              child: Column(
                children: [
                  StitchHeader(
                    title: 'Digital Bill',
                    urduTitle: 'ڈیجیٹل بل',
                    onBack: () => context.go('/customers/${widget.customerId}'),
                  ),
                  Expanded(
                    child: FutureBuilder<Map<String, dynamic>>(
                      future: _previewData(),
                      builder: (context, snapshot) {
                        final customer =
                            snapshot.data?['customer'] as Map<String, dynamic>?;
                        final deliveries =
                            (snapshot.data?['deliveries'] as List<dynamic>?)
                                ?.cast<Map<String, dynamic>>() ??
                            const <Map<String, dynamic>>[];
                        final payments =
                            (snapshot.data?['payments'] as List<dynamic>?)
                                ?.cast<Map<String, dynamic>>() ??
                            const <Map<String, dynamic>>[];
                        final billDeliveries = deliveries
                            .take(_billRecordLimit)
                            .toList();
                        final previewPageCount = deliveries.isEmpty
                            ? 1
                            : (deliveries.length / _billRecordLimit).ceil();

                        return ListView(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceCard,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x1A1F2329),
                                    blurRadius: 16,
                                    offset: Offset(0, 8),
                                    spreadRadius: -8,
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SwitchListTile.adaptive(
                                    contentPadding: EdgeInsets.zero,
                                    value: _includeOldBalance,
                                    onChanged: (value) => setState(
                                      () => _includeOldBalance = value,
                                    ),
                                    title: const Text(
                                      'پرانا حساب',
                                      textDirection: ui.TextDirection.rtl,
                                      style: TextStyle(
                                        color: AppColors.ink,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${dateFormat.format(_from)} - ${dateFormat.format(_to)}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: AppColors.ink,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      OutlinedButton(
                                        onPressed: () {
                                          final to = businessToday;
                                          _setPeriod(
                                            clampToBusinessDate(
                                              to.subtract(
                                                const Duration(days: 30),
                                              ),
                                            ),
                                            to,
                                          );
                                        },
                                        child: const Text('پچھلے 30 دن'),
                                      ),
                                      OutlinedButton(
                                        onPressed: () {
                                          final now = businessToday;
                                          _setPeriod(
                                            DateTime(now.year, now.month, 1),
                                            now,
                                          );
                                        },
                                        child: const Text('اس مہینہ'),
                                      ),
                                      OutlinedButton(
                                        onPressed: () async {
                                          final date = await showDatePicker(
                                            context: context,
                                            initialDate: _from,
                                            firstDate: earliestBusinessDate,
                                            lastDate: _to,
                                          );
                                          if (date != null) {
                                            setState(
                                              () => _from = clampToBusinessDate(
                                                date,
                                              ),
                                            );
                                          }
                                        },
                                        child: Text('از: ${_date(_from)}'),
                                      ),
                                      OutlinedButton(
                                        onPressed: () async {
                                          final date = await showDatePicker(
                                            context: context,
                                            initialDate: _to,
                                            firstDate: _from,
                                            lastDate: businessToday,
                                          );
                                          if (date != null) {
                                            setState(
                                              () => _to = clampToBusinessDate(
                                                date,
                                              ),
                                            );
                                          }
                                        },
                                        child: Text('تا: ${_date(_to)}'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceCard,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x1A1F2329),
                                    blurRadius: 18,
                                    offset: Offset(0, 8),
                                    spreadRadius: -8,
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    customer?['name']?.toString() ?? 'Customer',
                                    textDirection: ui.TextDirection.rtl,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      color: AppColors.ink,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'بل نمبر: HB-NNNN',
                                    textDirection: ui.TextDirection.rtl,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      color: AppColors.inkMuted,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  const Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'تفصیل',
                                          textDirection: ui.TextDirection.rtl,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Text('رقم'),
                                    ],
                                  ),
                                  const Divider(height: 20),
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting)
                                    const SkeletonLoading(
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                        child: SkeletonList(itemCount: 5),
                                      ),
                                    )
                                  else if (snapshot.hasError)
                                    const Text('بل کی تفصیل لوڈ نہیں ہو سکی')
                                  else
                                    for (final row in billDeliveries)
                                      _BillPreviewRow(row: row),
                                  if (previewPageCount > 1)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 10),
                                      child: Text(
                                        'بل $previewPageCount صفحات پر جاری رہے گا',
                                        textDirection: ui.TextDirection.rtl,
                                        style: const TextStyle(
                                          color: AppColors.terracotta,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  const Divider(height: 24),
                                  _BillSummaryRow(
                                    label: 'وصول شدہ رقم',
                                    value: payments
                                        .fold<Decimal>(
                                          Decimal.zero,
                                          (sum, row) =>
                                              sum +
                                              (Decimal.tryParse(
                                                    row['amount']?.toString() ??
                                                        '',
                                                  ) ??
                                                  Decimal.zero),
                                        )
                                        .toString(),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 56,
                              child: ElevatedButton.icon(
                                onPressed: _isSharing ? null : _shareBill,
                                icon: _isSharing
                                    ? const SkeletonLoading(
                                        child: SkeletonBox(
                                          width: 20,
                                          height: 20,
                                          radius: 10,
                                        ),
                                      )
                                    : const Icon(Icons.share_outlined),
                                label: Text(
                                  _isSharing
                                      ? 'بل تیار ہو رہا ہے...'
                                      : 'بل شیئر کریں',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.navyDeep,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            if (captureData != null)
              Positioned(
                left: -5000,
                top: 0,
                child: SizedBox(
                  width: 390,
                  child: Column(
                    children: [
                      for (var index = 0; index < _captureKeys.length; index++)
                        RepaintBoundary(
                          key: _captureKeys[index],
                          child: _BillImagePage(
                            data: captureData,
                            pageIndex: index,
                            pageCount: _captureKeys.length,
                            period:
                                '${dateFormat.format(_from)} - ${dateFormat.format(_to)}',
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BillPreviewRow extends StatelessWidget {
  const _BillPreviewRow({required this.row});

  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) {
    final item = _billRelationName(row['items']);
    final date = row['delivery_date']?.toString() ?? '';
    final loads = row['loads']?.toString() ?? '';
    final unit = row['unit']?.toString() ?? '';
    final rate = row['rate']?.toString() ?? '';
    final total = row['total']?.toString() ?? '';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              '$date  $loads $item $unit · ریٹ $rate',
              textDirection: ui.TextDirection.rtl,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'روپے $total',
            textDirection: ui.TextDirection.rtl,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _BillSummaryRow extends StatelessWidget {
  const _BillSummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          textDirection: ui.TextDirection.rtl,
          style: const TextStyle(
            color: AppColors.inkMuted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      Text(
        'روپے $value',
        textDirection: ui.TextDirection.rtl,
        style: const TextStyle(
          color: AppColors.ink,
          fontSize: 13,
          fontWeight: FontWeight.w900,
        ),
      ),
    ],
  );
}

class _BillImagePage extends StatelessWidget {
  const _BillImagePage({
    required this.data,
    required this.pageIndex,
    required this.pageCount,
    required this.period,
  });

  final Map<String, dynamic> data;
  final int pageIndex;
  final int pageCount;
  final String period;

  @override
  Widget build(BuildContext context) {
    final customer = data['customer'] as Map<String, dynamic>?;
    final deliveries =
        (data['deliveries'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ??
        const <Map<String, dynamic>>[];
    final payments =
        (data['payments'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ??
        const <Map<String, dynamic>>[];
    final openingBalance = data['openingBalance'] is Decimal
        ? data['openingBalance'] as Decimal
        : Decimal.zero;

    final start = pageIndex * 15;
    final end = (start + 15).clamp(0, deliveries.length);
    final pageDeliveries = deliveries.isEmpty
        ? const <Map<String, dynamic>>[]
        : deliveries.sublist(start, end);
    final isLastPage = pageIndex == pageCount - 1;

    final totalBilled = deliveries.fold<Decimal>(
      Decimal.zero,
      (sum, row) =>
          sum +
          (Decimal.tryParse(row['total']?.toString() ?? '') ?? Decimal.zero),
    );
    final totalPaid = payments.fold<Decimal>(
      Decimal.zero,
      (sum, row) =>
          sum +
          (Decimal.tryParse(row['amount']?.toString() ?? '') ?? Decimal.zero),
    );
    final remaining = openingBalance + totalBilled - totalPaid;

    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Container(
        width: 390,
        color: AppColors.surfaceCard,
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'صداقت میٹریل سپلائرز',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'بل نمبر: HB-NNNN  |  صفحہ ${pageIndex + 1} از $pageCount',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.inkMuted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'کسٹمر: ${customer?['name']?.toString() ?? 'Customer'}',
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'مدت: $period',
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Divider(height: 24),
            const Row(
              children: [
                Expanded(flex: 3, child: Text('تفصیل')),
                Expanded(child: Text('رقم', textAlign: TextAlign.left)),
              ],
            ),
            const Divider(height: 16),
            for (final row in pageDeliveries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        '${row['delivery_date'] ?? ''}  ${row['loads'] ?? ''} ${_billRelationName(row['items'])} ${row['unit'] ?? ''} · ریٹ ${row['rate'] ?? ''}',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${row['total'] ?? ''} روپے',
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (!isLastPage)
              const Padding(
                padding: EdgeInsets.only(top: 14),
                child: Text(
                  'اگلے صفحے پر جاری',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.terracotta,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            if (isLastPage) ...[
              const Divider(height: 24),
              _ImageSummaryRow(label: 'پرانا حساب', value: openingBalance),
              _ImageSummaryRow(label: 'کل بل', value: totalBilled),
              _ImageSummaryRow(label: 'وصول شدہ', value: totalPaid),
              const Divider(height: 16),
              _ImageSummaryRow(
                label: 'باقی رقم',
                value: remaining,
                emphasized: true,
              ),
              const SizedBox(height: 18),
              const Text(
                'دستخط',
                textAlign: TextAlign.left,
                style: TextStyle(
                  color: AppColors.inkMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ImageSummaryRow extends StatelessWidget {
  const _ImageSummaryRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final Decimal value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: emphasized ? AppColors.terracotta : AppColors.ink,
              fontSize: emphasized ? 14 : 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          'روپے ${value.toString()}',
          textDirection: ui.TextDirection.rtl,
          style: TextStyle(
            color: emphasized ? AppColors.terracotta : AppColors.ink,
            fontSize: emphasized ? 14 : 12,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );
}

String _billRelationName(dynamic relation) {
  if (relation is Map) return relation['name']?.toString() ?? '';
  if (relation is List && relation.isNotEmpty && relation.first is Map) {
    return (relation.first as Map)['name']?.toString() ?? '';
  }
  return '';
}
