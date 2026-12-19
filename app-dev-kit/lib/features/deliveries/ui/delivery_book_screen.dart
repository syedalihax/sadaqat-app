import 'dart:async';
import 'dart:io';
import 'dart:ui' show ImageFilter;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthException, AuthRetryableFetchException, PostgrestException;

import '../../../../core/utils/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/business_dates.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../data/business_book_repository.dart';

class BusinessBookScreen extends ConsumerStatefulWidget {
  const BusinessBookScreen({super.key, required this.kind});

  final BusinessBookKind kind;

  @override
  ConsumerState<BusinessBookScreen> createState() => _BusinessBookScreenState();
}

class _BusinessBookScreenState extends ConsumerState<BusinessBookScreen> {
  late DateTime _start = businessToday;
  late DateTime _end = businessToday;
  BusinessBookSnapshot? _snapshot;
  String? _error;
  bool _loading = true;
  bool _cashVisible = true;

  bool get _isDumper => widget.kind == BusinessBookKind.dumper;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final snapshot = await ref
          .read(businessBookRepositoryProvider)
          .fetch(kind: widget.kind, start: _start, end: _end);
      if (!mounted) return;
      setState(() {
        _snapshot = snapshot;
        _loading = false;
      });
    } on AuthRetryableFetchException catch (error) {
      _loadError('Connection failed: $error');
    } on SocketException catch (error) {
      _loadError('Connection failed: $error');
    } on TimeoutException catch (error) {
      _loadError('Book request timed out: $error');
    } on AuthException catch (error) {
      _loadError('Authentication error: $error');
    } on PostgrestException catch (error) {
      _loadError('Database book query failed: ${error.message}');
    } on StateError catch (error) {
      _loadError(error.message);
    } on FormatException catch (error) {
      _loadError('Book data was invalid: $error');
    }
  }

  void _loadError(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _loading = false;
    });
  }

  Future<void> _chooseRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: earliestBusinessDate,
      lastDate: businessDatePickerLastDate(),
      initialDateRange: DateTimeRange(start: _start, end: _end),
    );
    if (range == null) return;
    setState(() {
      _start = range.start;
      _end = range.end;
    });
    await _load();
  }

  Future<void> _setPreset(String preset) async {
    final strings = AppLocalizations.of(context);
    final today = businessToday;
    setState(() {
      if (preset == strings.bookToday) {
        _start = today;
        _end = today;
      } else if (preset == strings.bookThisMonth) {
        _start = clampToBusinessDate(DateTime(today.year, today.month));
        _end = today;
      } else {
        _start = earliestBusinessDate;
        _end = today;
      }
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final snapshot = _snapshot;
    if (_isDumper) return _dumperScreen(strings, snapshot);

    return _generalScreen(strings, snapshot);
  }

  Widget _generalScreen(
    AppLocalizations strings,
    BusinessBookSnapshot? snapshot,
  ) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              _generalHeader(strings),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? _errorView(strings)
                    : _generalContent(snapshot!, strings),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _generalHeader(AppLocalizations strings) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: const BoxDecoration(
      color: AppColors.navyDeep,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      boxShadow: [
        BoxShadow(
          color: Color(0x4D141A26),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Back',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
          style: IconButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            fixedSize: const Size(40, 40),
            padding: EdgeInsets.zero,
          ),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 22,
            color: Colors.white,
          ),
        ),
        const Expanded(
          child: Column(
            children: [
              Text(
                'General Book',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'جنرل کھاتہ',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  color: AppColors.goldBright,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Notifications',
          onPressed: _loading ? null : _load,
          style: IconButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            fixedSize: const Size(40, 40),
            padding: EdgeInsets.zero,
          ),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Center(
                child: Icon(
                  Icons.notifications_none_rounded,
                  size: 20,
                  color: Colors.white,
                ),
              ),
              Positioned(
                right: 1,
                top: 1,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.goldBright,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.navyDeep, width: 2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _generalContent(
    BusinessBookSnapshot snapshot,
    AppLocalizations strings,
  ) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
    children: [
      _generalCashCard(snapshot),
      const SizedBox(height: 20),
      Row(
        children: [
          const Expanded(
            child: Text(
              'General Actions',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const Text(
            'جنرل کھاتے میں شامل کریں',
            textDirection: TextDirection.rtl,
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _DumperActionCard(
              icon: 'assets/icons/home/entry-delivery.svg',
              englishLabel: 'Add New',
              urduLabel: 'نیا اندراج',
              onTap: () => _openDumperRoute('/deliveries/new'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _DumperActionCard(
              icon: 'assets/icons/home/action-expense.svg',
              englishLabel: 'Expenses',
              urduLabel: 'اخراجات',
              onTap: () => _openDumperRoute('/operations?tab=2'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _DumperActionCard(
              icon: 'assets/icons/home/entry-handover.svg',
              englishLabel: 'Handover',
              urduLabel: strings.menuCashHandover,
              onTap: () => _openDumperRoute('/cash'),
            ),
          ),
        ],
      ),
      const SizedBox(height: 20),
      _dumperRecordsHeading(strings),
      const SizedBox(height: 10),
      if (snapshot.records.isEmpty)
        _emptyState(strings)
      else
        _generalRecordList(snapshot.records),
    ],
  );

  Widget _generalRecordList(List<BusinessBookRecord> records) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Color(0x161F2329),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: Column(
      children: [
        for (var index = 0; index < records.length; index++) ...[
          if (index > 0)
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.surfaceSoft,
            ),
          _generalRecordTile(records[index]),
        ],
      ],
    ),
  );

  Widget _generalRecordTile(BusinessBookRecord record) {
    final amountColor = record.direction == 1
        ? const Color(0xFF15803D)
        : record.direction == -1
        ? const Color(0xFFDC2626)
        : AppColors.ink;
    final amountPrefix = record.direction == 1
        ? '+'
        : record.direction == -1
        ? '-'
        : '';
    final subtitle = record.detail.isEmpty
        ? formatUrduDate(record.occurredAt)
        : record.detail;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
      child: Row(
        children: [
          SvgPicture.asset(
            _dumperRecordAsset(record.kind),
            width: 34,
            height: 34,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.title.isEmpty ? 'ریکارڈ' : record.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
          const SizedBox(width: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              '$amountPrefix${formatIndianNumber(record.amount)}',
              style: TextStyle(
                color: amountColor,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _generalCashCard(BusinessBookSnapshot snapshot) => Container(
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF134E4A), Color(0xFF0F3F3C), Color(0xFF0A2E2B)],
      ),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33141A26),
          blurRadius: 22,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        children: [
          Positioned(
            right: -38,
            top: -38,
            child: _cashGlow(144, AppColors.goldBright.withValues(alpha: 0.15)),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/icons/dumper/cash-chip.svg',
                      width: 36,
                      height: 28,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'General Work',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'آج کا جنرل کام',
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              color: AppColors.goldBright,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: _cashVisible
                          ? 'Hide general work total'
                          : 'Show general work total',
                      onPressed: () =>
                          setState(() => _cashVisible = !_cashVisible),
                      style: IconButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.white.withValues(alpha: 0.1),
                        fixedSize: const Size(36, 36),
                        padding: EdgeInsets.zero,
                      ),
                      icon: Icon(
                        _cashVisible
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_rounded,
                        size: 18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  _cashVisible
                      ? 'Rs. ${formatIndianNumber(snapshot.todayWorkTotal)}'
                      : 'Rs. ••••••',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.15),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'TODAY آج',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Directionality(
                            textDirection: TextDirection.rtl,
                            child: Text(
                              '${snapshot.todayLoads} ٹریکٹر لوڈ  |  آج کے خرچے ${formatIndianNumber(snapshot.todayCashSpent)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 46,
                      height: 28,
                      child: Stack(
                        children: [
                          Positioned(
                            left: 0,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE0001B),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: const BoxDecoration(
                                color: AppColors.goldBright,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _dumperScreen(
    AppLocalizations strings,
    BusinessBookSnapshot? snapshot,
  ) {
    return Scaffold(
      backgroundColor: AppColors.navyDeep,
      body: SafeArea(
        bottom: false,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              _dumperHeader(strings),
              Expanded(
                child: ColoredBox(
                  color: AppColors.surface,
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _error != null
                      ? _errorView(strings)
                      : _dumperContent(snapshot!, strings),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dumperHeader(AppLocalizations strings) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: const BoxDecoration(
      color: AppColors.navyDeep,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      boxShadow: [
        BoxShadow(
          color: Color(0x4D141A26),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Back',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
          style: IconButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            fixedSize: const Size(40, 40),
            padding: EdgeInsets.zero,
          ),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 22,
            color: Colors.white,
          ),
        ),
        const Expanded(
          child: Column(
            children: [
              Text(
                'Dumper Book',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'ڈمپر کھاتہ',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  color: AppColors.goldBright,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 40,
          height: 40,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.goldBright,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.navyDeep, width: 2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _dumperContent(
    BusinessBookSnapshot snapshot,
    AppLocalizations strings,
  ) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
    children: [
      _dumperCashCard(snapshot),
      const SizedBox(height: 20),
      Row(
        children: [
          const Expanded(
            child: Text(
              'Dumper Actions',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const Text(
            'ڈمپر کھاتہ اندراجات',
            textDirection: TextDirection.rtl,
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _DumperActionCard(
              key: const ValueKey('dumper-action-new-load'),
              icon: 'assets/icons/home/book-dumper.svg',
              englishLabel: 'New Load',
              urduLabel: 'نیا ڈمپر لوڈ',
              onTap: () => _openDumperRoute('/deliveries/new'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _DumperActionCard(
              key: const ValueKey('dumper-action-expenses'),
              icon: 'assets/icons/home/action-expense.svg',
              englishLabel: 'Expenses',
              urduLabel: 'اخراجات',
              onTap: () => _openDumperRoute('/operations?tab=2'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _DumperActionCard(
              key: const ValueKey('dumper-action-handover'),
              icon: 'assets/icons/home/entry-handover.svg',
              englishLabel: 'Handover',
              urduLabel: strings.menuCashHandover,
              onTap: () => _openDumperRoute('/cash'),
            ),
          ),
        ],
      ),
      const SizedBox(height: 20),
      _dumperRecordsHeading(strings),
      const SizedBox(height: 10),
      if (snapshot.records.isEmpty)
        _emptyState(strings)
      else
        _dumperRecordList(snapshot.records),
    ],
  );

  Widget _dumperCashCard(BusinessBookSnapshot snapshot) => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.amberClay,
          AppColors.amberClay,
          AppColors.goldBrand.withValues(alpha: 0.85),
        ],
      ),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: AppColors.goldBrand.withValues(alpha: 0.4)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1A1F2329),
          blurRadius: 22,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -38,
            top: -42,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: _cashGlow(144, Colors.white.withValues(alpha: 0.28)),
            ),
          ),
          Positioned(
            right: 12,
            bottom: -48,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: _cashGlow(
                128,
                AppColors.amberDark.withValues(alpha: 0.12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/icons/dumper/cash-chip.svg',
                      width: 36,
                      height: 28,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Driver Cash',
                            style: TextStyle(
                              color: AppColors.navyDeep,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'ڈرائیور کے پاس پیسہ',
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              color: AppColors.navyMid,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('dumper-cash-visibility'),
                      tooltip: _cashVisible
                          ? 'Hide driver cash'
                          : 'Show driver cash',
                      onPressed: () =>
                          setState(() => _cashVisible = !_cashVisible),
                      style: IconButton.styleFrom(
                        foregroundColor: AppColors.navyDeep,
                        backgroundColor: AppColors.navyDeep.withValues(
                          alpha: 0.1,
                        ),
                        fixedSize: const Size(36, 36),
                        padding: EdgeInsets.zero,
                      ),
                      icon: Icon(
                        _cashVisible
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_rounded,
                        size: 18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  _cashVisible
                      ? 'Rs. ${formatIndianNumber(snapshot.cashBalance)}'
                      : 'Rs. ••••••',
                  key: const ValueKey('dumper-cash-balance'),
                  style: const TextStyle(
                    color: AppColors.navyDeep,
                    fontSize: 30,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  height: 1,
                  color: AppColors.navyDeep.withValues(alpha: 0.15),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Text(
                                'TODAY',
                                style: TextStyle(
                                  color: AppColors.navyMid,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.7,
                                ),
                              ),
                              SizedBox(width: 6),
                              Text(
                                'آج',
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  color: AppColors.navyDeep,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Directionality(
                            textDirection: TextDirection.rtl,
                            child: Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  '${snapshot.todayLoads} لوڈ',
                                  style: const TextStyle(
                                    color: AppColors.navyDeep,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const Text(
                                  '|',
                                  style: TextStyle(
                                    color: Color(0x668F5900),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'آج کے خرچے ${formatIndianNumber(snapshot.todayCashSpent)}',
                                  style: const TextStyle(
                                    color: AppColors.navyDeep,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SvgPicture.asset(
                      'assets/icons/home/cash-bubbles.svg',
                      width: 46,
                      height: 28,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _cashGlow(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );

  Widget _dumperRecordsHeading(AppLocalizations strings) {
    final isOneDay =
        _start.year == _end.year &&
        _start.month == _end.month &&
        _start.day == _end.day;
    final heading = isOneDay
        ? '${DateFormat('d MMM', 'en').format(_start)} Records'
        : strings.bookRecords;
    final subheading = isOneDay
        ? '${formatShortUrduDate(_start)} کے ریکارڈز'
        : '${formatDateInput(_start)} – ${formatDateInput(_end)}';

    return Row(
      children: [
        Expanded(
          child: Text(
            heading,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          subheading,
          textDirection: TextDirection.rtl,
          style: const TextStyle(
            color: AppColors.ink,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        PopupMenuButton<String>(
          tooltip: strings.bookCustomRange,
          padding: EdgeInsets.zero,
          icon: const Icon(
            Icons.calendar_month_outlined,
            color: AppColors.inkMuted,
            size: 20,
          ),
          onSelected: (choice) {
            if (choice == 'custom') {
              _chooseRange();
            } else {
              _setPreset(choice);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: strings.bookToday,
              child: Text(strings.bookToday),
            ),
            PopupMenuItem(
              value: strings.bookThisMonth,
              child: Text(strings.bookThisMonth),
            ),
            PopupMenuItem(value: strings.bookAll, child: Text(strings.bookAll)),
            PopupMenuItem(
              value: 'custom',
              child: Text(strings.bookCustomRange),
            ),
          ],
        ),
      ],
    );
  }

  Widget _dumperRecordList(List<BusinessBookRecord> records) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Color(0x161F2329),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: Column(
      children: [
        for (var index = 0; index < records.length; index++) ...[
          if (index > 0)
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.surfaceSoft,
            ),
          _dumperRecordTile(records[index]),
        ],
      ],
    ),
  );

  Widget _dumperRecordTile(BusinessBookRecord record) {
    final isTransfer =
        record.kind == BusinessBookRecordKind.transferIn ||
        record.kind == BusinessBookRecordKind.transferOut;
    final amountColor = isTransfer
        ? AppColors.amberDark
        : record.direction == 1
        ? const Color(0xFF15803D)
        : record.direction == -1
        ? const Color(0xFFDC2626)
        : AppColors.ink;
    final amountPrefix = isTransfer
        ? '⇄ '
        : record.direction == 1
        ? '+'
        : record.direction == -1
        ? '-'
        : '↑ ';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
      child: Row(
        children: [
          SvgPicture.asset(
            _dumperRecordAsset(record.kind),
            width: 34,
            height: 34,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _dumperRecordTitle(record),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _dumperRecordSubtitle(record),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
          const SizedBox(width: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              '$amountPrefix${formatIndianNumber(record.amount)}',
              style: TextStyle(
                color: amountColor,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _dumperRecordTitle(BusinessBookRecord record) {
    final titleParts = record.title.split(' · ');
    switch (record.kind) {
      case BusinessBookRecordKind.delivery:
        final details = record.detail.split(' · ');
        final material = details.isEmpty ? '' : _materialName(details.first);
        final loadText = details.length > 2 ? details[2] : '';
        final loadCount = RegExp(r'\d+').firstMatch(loadText)?.group(0);
        final loadSummary = [
          ?loadCount,
          'ڈمپر',
          if (material.isNotEmpty) material,
        ].join(' ');
        return record.title.isEmpty
            ? loadSummary
            : '${record.title} - $loadSummary';
      case BusinessBookRecordKind.payment:
        final customer = titleParts.length > 1 ? titleParts.last : '';
        return customer.isEmpty ? 'نقد وصولی' : '$customer - نقد وصولی';
      case BusinessBookRecordKind.purchase:
        final supplier = titleParts.isEmpty
            ? 'سپلائر'
            : _supplierName(titleParts.first);
        final material = titleParts.length > 1
            ? _materialName(titleParts.last)
            : 'سامان';
        return '$supplier - $material خریداری';
      case BusinessBookRecordKind.diesel:
        return 'ڈیزل خریداری';
      case BusinessBookRecordKind.expense:
        return _expenseName(record.title);
      case BusinessBookRecordKind.transferIn:
        return 'مالک سے نقدی وصولی';
      case BusinessBookRecordKind.transferOut:
        return 'مالک کو نقدی حوالگی';
      case BusinessBookRecordKind.adjustment:
        return 'نقدی کی درستی';
      case BusinessBookRecordKind.service:
        return _serviceName(record.title);
    }
  }

  String _dumperRecordSubtitle(BusinessBookRecord record) {
    switch (record.kind) {
      case BusinessBookRecordKind.delivery:
        return 'ڈمپر لوڈ';
      case BusinessBookRecordKind.payment:
      case BusinessBookRecordKind.purchase:
      case BusinessBookRecordKind.diesel:
      case BusinessBookRecordKind.expense:
        return 'ڈرائیور کے پاس نقدی';
      case BusinessBookRecordKind.transferIn:
      case BusinessBookRecordKind.transferOut:
        return 'نقدی منتقلی';
      case BusinessBookRecordKind.adjustment:
        return 'نقدی کی درستی';
      case BusinessBookRecordKind.service:
        return 'ڈمپر خدمات';
    }
  }

  String _materialName(String value) => switch (value.trim().toLowerCase()) {
    'ret' || 'sand' => 'ریت',
    'int' || 'brick' => 'اینٹ',
    'bajri' || 'gravel' => 'بجری',
    'purana' => 'پرانا مال',
    'kachra' || 'debris' => 'کچرا',
    'crush' => 'کرش',
    'crusher' => 'کرشر',
    _ => value,
  };

  String _supplierName(String value) => switch (value.trim().toLowerCase()) {
    'crusher' => 'کرشر',
    'pump' => 'پمپ',
    _ => value,
  };

  String _expenseName(String value) => switch (value.trim().toLowerCase()) {
    'labour/loading' || 'labor/loading' => 'مزدوری / لوڈنگ',
    'fuel' || 'diesel' => 'ایندھن',
    'vehicle repair' || 'repair/maintenance' => 'گاڑی کی مرمت',
    'food' || 'driver food' => 'کھانا',
    'salary' || 'driver salary' => 'تنخواہ',
    'other' || 'miscellaneous' => 'دیگر خرچ',
    '' || 'cash expense' => 'نقد خرچ',
    _ => value,
  };

  String _serviceName(String value) => switch (value.trim().toLowerCase()) {
    'loading' || 'loading service' => 'لوڈنگ',
    'transport' || 'transportation' => 'ترسیل',
    'other' => 'دیگر خدمات',
    _ => value,
  };

  String _dumperRecordAsset(BusinessBookRecordKind kind) => switch (kind) {
    BusinessBookRecordKind.delivery => 'assets/icons/home/entry-delivery.svg',
    BusinessBookRecordKind.service => 'assets/icons/home/entry-debris.svg',
    BusinessBookRecordKind.payment => 'assets/icons/home/entry-payment.svg',
    BusinessBookRecordKind.purchase => 'assets/icons/dumper/entry-purchase.svg',
    BusinessBookRecordKind.diesel => 'assets/icons/home/action-diesel.svg',
    BusinessBookRecordKind.expense => 'assets/icons/home/entry-expense.svg',
    BusinessBookRecordKind.transferIn ||
    BusinessBookRecordKind.transferOut ||
    BusinessBookRecordKind.adjustment => 'assets/icons/home/entry-handover.svg',
  };

  Future<void> _openDumperRoute(String path) async {
    await context.push<void>(path);
    if (mounted) await _load();
  }

  Widget _errorView(AppLocalizations strings) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline,
            color: AppColors.terracotta,
            size: 36,
          ),
          const SizedBox(height: 12),
          Text(strings.bookLoadFailed),
          const SizedBox(height: 8),
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _load, child: Text(strings.retry)),
        ],
      ),
    ),
  );

  Widget _emptyState(AppLocalizations strings) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      children: [
        const Icon(Icons.inbox_outlined, size: 36, color: AppColors.inkMuted),
        const SizedBox(height: 8),
        Text(strings.bookNoRecords),
      ],
    ),
  );
}

class _DumperActionCard extends StatelessWidget {
  const _DumperActionCard({
    super.key,
    required this.icon,
    required this.englishLabel,
    required this.urduLabel,
    required this.onTap,
  });

  final String icon;
  final String englishLabel;
  final String urduLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surfaceCard,
    borderRadius: BorderRadius.circular(16),
    elevation: 3,
    shadowColor: const Color(0x171F2329),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(icon, width: 42, height: 42),
            const SizedBox(height: 8),
            Text(
              englishLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 11,
                height: 1.2,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              urduLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.inkMuted,
                fontSize: 10,
                height: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
