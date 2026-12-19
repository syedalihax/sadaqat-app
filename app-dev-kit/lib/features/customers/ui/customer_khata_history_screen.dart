import 'package:decimal/decimal.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/stitch_header.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../data/customer.dart';
import '../providers/customer_providers.dart';

class CustomerKhataHistoryScreen extends ConsumerStatefulWidget {
  const CustomerKhataHistoryScreen({super.key, required this.customerId});

  final String customerId;

  @override
  ConsumerState<CustomerKhataHistoryScreen> createState() =>
      _CustomerKhataHistoryScreenState();
}

class _CustomerKhataHistoryScreenState
    extends ConsumerState<CustomerKhataHistoryScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  String _filter = 'all';
  int _limit = 15;

  @override
  Widget build(BuildContext context) {
    final customer = ref.watch(customerDetailsProvider(widget.customerId));
    final entries = ref.watch(customerEntriesProvider(widget.customerId));

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              customer.when(
                loading: () => const StitchHeader(
                  title: '...',
                  urduTitle: '',
                  urduColor: Colors.white70,
                ),
                error: (error, stackTrace) => const StitchHeader(
                  title: '...',
                  urduTitle: '',
                  urduColor: Colors.white70,
                ),
                data: (item) => StitchHeader(
                  title: item?.name ?? '',
                  urduTitle: item?.address.isEmpty ?? true
                      ? 'کار تفصیل دستیاب نہیں'
                      : 'کار: ${item!.address}',
                  urduColor: Colors.white70,
                  titleSize: 19,
                  onBack: () => context.pop(),
                ),
              ),
              Expanded(
                child: entries.when(
                  loading: () => SkeletonLoading(
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(16, 16, 16, 24),
                      physics: NeverScrollableScrollPhysics(),
                      children: [
                        SkeletonCard(height: 54, radius: 16),
                        SizedBox(height: 10),
                        SkeletonCard(height: 74, radius: 16),
                        SizedBox(height: 12),
                        SkeletonBox(height: 36, radius: 18),
                        SizedBox(height: 12),
                        SkeletonList(itemCount: 6),
                      ],
                    ),
                  ),
                  error: (error, stackTrace) =>
                      const Center(child: Text('کھاتہ ریکارڈز لوڈ نہیں ہوئے')),
                  data: (items) => _buildContent(items),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(List<CustomerAccountEntry> items) {
    var monthItems = items.where(
      (entry) =>
          entry.occurredAt.year == _month.year &&
          entry.occurredAt.month == _month.month,
    );
    if (_filter == 'delivery') {
      monthItems = monthItems.where((entry) => !entry.isPayment);
    } else if (_filter == 'payment') {
      monthItems = monthItems.where((entry) => entry.isPayment);
    }
    final filtered = monthItems.toList();
    final visible = filtered.take(_limit).toList();

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity == null) return;
        if (details.primaryVelocity! < -200) {
          final now = DateTime.now();
          final next = DateTime(_month.year, _month.month + 1);
          if (!next.isAfter(DateTime(now.year, now.month))) {
            setState(() {
              _month = next;
              _limit = 15;
            });
          }
        } else if (details.primaryVelocity! > 200) {
          setState(() {
            _month = DateTime(_month.year, _month.month - 1);
            _limit = 15;
          });
        }
      },
      child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        _MonthSelector(
          month: _month,
          onPrevious: () => setState(() {
            _month = DateTime(_month.year, _month.month - 1);
            _limit = 15;
          }),
          onNext: () {
            final now = DateTime.now();
            final next = DateTime(_month.year, _month.month + 1);
            if (next.isAfter(DateTime(now.year, now.month))) return;
            setState(() {
              _month = next;
              _limit = 15;
            });
          },
          onMonthTap: () => _showMonthPicker(context, filtered),
        ),
        const SizedBox(height: 10),
        _SummaryStrip(items: filtered),
        const SizedBox(height: 12),
        Row(
          children: [
            _FilterPill(
              label: 'All',
              selected: _filter == 'all',
              onTap: () => setState(() {
                _filter = 'all';
                _limit = 15;
              }),
            ),
            const SizedBox(width: 6),
            _FilterPill(
              label: 'لوڈز',
              urdu: true,
              selected: _filter == 'delivery',
              onTap: () => setState(() {
                _filter = 'delivery';
                _limit = 15;
              }),
            ),
            const SizedBox(width: 6),
            _FilterPill(
              label: 'وصول شدہ',
              urdu: true,
              selected: _filter == 'payment',
              onTap: () => setState(() {
                _filter = 'payment';
                _limit = 15;
              }),
            ),
            const Spacer(),
            Text(
              '${visible.length}/${filtered.length} Records',
              style: const TextStyle(
                color: AppColors.inkMuted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A1F2329),
                blurRadius: 22,
                offset: Offset(0, 10),
                spreadRadius: -8,
              ),
            ],
          ),
          child: Column(
            children: [
              for (var index = 0; index < visible.length; index++) ...[
                if (index > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.surfaceSoft,
                  ),
                InkWell(
                  onTap: () => _showEntryDetail(context, visible[index]),
                  child: _HistoryTile(entry: visible[index]),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (filtered.length > visible.length)
          OutlinedButton.icon(
            onPressed: () => setState(() => _limit += 5),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
              backgroundColor: AppColors.surfaceCard,
              foregroundColor: AppColors.navyDeep,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
            label: Text(
              '${filtered.length - visible.length} More',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          )
        else
          const Text(
            'اس مہینے کے تمام ریکارڈز مکمل ہو گئے',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              color: AppColors.inkMuted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
      ),
    );
  }

  Future<void> _showMonthPicker(
    BuildContext context,
    List<CustomerAccountEntry> allMonthItems,
  ) async {
    final now = DateTime.now();
    final months = List<DateTime>.generate(
      12,
      (index) => DateTime(now.year, now.month - index),
    );

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        decoration: const BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              for (final month in months)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _month = month;
                        _limit = 15;
                      });
                      Navigator.pop(sheetContext);
                    },
                    child: Container(
                      height: 54,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: month.year == _month.year &&
                                month.month == _month.month
                            ? AppColors.navyDeep
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${_urduMonth(month.month)} ${month.year}',
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          color: month.year == _month.year &&
                                  month.month == _month.month
                              ? Colors.white
                              : AppColors.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _urduMonth(int month) => const {
        1: 'جنوری',
        2: 'فروری',
        3: 'مارچ',
        4: 'اپریل',
        5: 'مئی',
        6: 'جون',
        7: 'جولائی',
        8: 'اگست',
        9: 'ستمبر',
        10: 'اکتوبر',
        11: 'نومبر',
        12: 'دسمبر',
      }[month] ?? '';

  void _showEntryDetail(BuildContext context, CustomerAccountEntry entry) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _EntryDetailSheet(entry: entry),
    );
  }
}

class _MonthSelector extends StatelessWidget {
  const _MonthSelector({
    required this.month,
    required this.onPrevious,
    required this.onNext,
    required this.onMonthTap,
  });

  final DateTime month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onMonthTap;

  @override
  Widget build(BuildContext context) {
    const urduMonths = <int, String>{
      1: 'جنوری',
      2: 'فروری',
      3: 'مارچ',
      4: 'اپریل',
      5: 'مئی',
      6: 'جون',
      7: 'جولائی',
      8: 'اگست',
      9: 'ستمبر',
      10: 'اکتوبر',
      11: 'نومبر',
      12: 'دسمبر',
    };
    return Container(
      height: 54,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A1F2329),
            blurRadius: 22,
            offset: Offset(0, 10),
            spreadRadius: -8,
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: InkWell(
              onTap: onMonthTap,
              borderRadius: BorderRadius.circular(12),
              child: Text(
                '${urduMonths[month.month]} ${month.year}',
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  color: AppColors.navyDeep,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}

class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip({required this.items});

  final List<CustomerAccountEntry> items;

  @override
  Widget build(BuildContext context) {
    var loads = Decimal.zero;
    var paid = Decimal.zero;
    for (final item in items) {
      if (item.isPayment) {
        paid += item.amount;
      } else {
        loads += item.amount;
      }
    }
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        children: [
          Expanded(
            child: _SummaryTile(
              label: 'کل لوڈز',
              value: formatIndianNumber(loads),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _SummaryTile(
              label: 'وصول شدہ',
              value: formatIndianNumber(paid),
              color: AppColors.cashIn,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _SummaryTile(
              label: 'بقایا',
              value: formatIndianNumber(loads - paid),
              color: AppColors.terracotta,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1A1F2329),
          blurRadius: 22,
          offset: Offset(0, 10),
          spreadRadius: -8,
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.inkMuted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          value,
          textDirection: TextDirection.ltr,
          style: TextStyle(
            color: color ?? AppColors.ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.urdu = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool urdu;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 30),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      backgroundColor: selected ? AppColors.navyDeep : AppColors.surfaceCard,
      foregroundColor: selected ? Colors.white : AppColors.inkMuted,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
    ),
    child: Text(
      label,
      textDirection: urdu ? TextDirection.rtl : TextDirection.ltr,
    ),
  );
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.entry});

  final CustomerAccountEntry entry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    child: Row(
      children: [
        Icon(
          entry.isPayment
              ? Icons.account_balance_wallet_outlined
              : Icons.local_shipping_outlined,
          size: 30,
          color: entry.isPayment ? AppColors.cashIn : AppColors.terracotta,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.isPayment ? 'نقد وصولی' : entry.title,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  entry.subtitle,
                  style: const TextStyle(
                    color: AppColors.inkMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        Text(
          formatIndianNumber(entry.amount),
          style: TextStyle(
            color: entry.isPayment ? AppColors.cashIn : AppColors.ink,
            fontSize: 13,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    ),
  );
}

class _EntryDetailSheet extends StatelessWidget {
  const _EntryDetailSheet({required this.entry});

  final CustomerAccountEntry entry;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 80),
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
    decoration: const BoxDecoration(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              entry.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            entry.subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.inkMuted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'کل رقم: ${formatIndianNumber(entry.amount)}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.navyDeep,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text('بند کریں'),
          ),
        ],
      ),
    ),
  );
}
