import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_info.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../data/home_dashboard.dart';
import '../providers/home_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final summary = ref.watch(homeDashboardProvider);
    final entries = ref.watch(homeEntriesProvider);
    final displayName = ref.watch(homeDisplayNameProvider);

    return Directionality(
      textDirection: ui.TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.navyDeep,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _Header(
                name: displayName.when(
                  data: (name) => name,
                  loading: () => null,
                  error: (error, stackTrace) => null,
                ),
              ),
              Expanded(
                child: ColoredBox(
                  color: AppColors.surface,
                  child: summary.when(
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.navyDeep,
                      ),
                    ),
                    error: (error, stack) => _HomeError(
                      message: strings.homeDashboardFailed,
                      retryLabel: strings.retry,
                      onRetry: () => ref.invalidate(homeDashboardProvider),
                    ),
                    data: (data) => RefreshIndicator(
                      color: AppColors.navyDeep,
                      onRefresh: () async {
                        ref.invalidate(homeDashboardProvider);
                        ref.invalidate(homeEntriesProvider);
                        ref.invalidate(homeDisplayNameProvider);
                        await Future.wait([
                          ref.read(homeDashboardProvider.future),
                          ref.read(homeEntriesProvider.future),
                        ]);
                      },
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        children: [
                          _CashCard(
                            title: strings.homeCashTitle,
                            amount: data.todayPaymentsTotal,
                            date: DateFormat('d MMM yyyy')
                                .format(DateTime.now()),
                          ),
                          const SizedBox(height: 20),
                          _SectionHeading(
                            english: 'Books',
                            urdu: strings.homeBooks,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _DashboardTile(
                                  title: 'Dumper Book',
                                  subtitle: strings.homeDumperBook,
                                  iconPath: 'assets/icons/home/book-dumper.svg',
                                  onTap: () => context.go('/dumper'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _DashboardTile(
                                  title: 'General Book',
                                  subtitle: strings.homeGeneralBook,
                                  iconPath:
                                      'assets/icons/home/book-general.svg',
                                  onTap: () => context.go('/general'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _DashboardTile(
                                  title: 'Customers',
                                  subtitle: strings.homeCustomerBook,
                                  iconPath:
                                      'assets/icons/home/book-customers.svg',
                                  onTap: () => context.go('/customers'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          _SectionHeading(
                            english: 'Business Operations',
                            urdu: strings.homeOperationsTitle,
                          ),
                          const SizedBox(height: 12),
                          _OperationsGrid(strings: strings),
                          const SizedBox(height: 20),
                          _SectionHeading(
                            english: "Today's Entries",
                            urdu: strings.homeTodayEntries,
                          ),
                          const SizedBox(height: 10),
                          entries.when(
                            loading: () => const _EntriesPlaceholder(
                              child: SizedBox(
                                height: 36,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.navyDeep,
                                  ),
                                ),
                              ),
                            ),
                            error: (error, stackTrace) => _EntriesPlaceholder(
                              child: Text(
                                strings.homeEntriesLoadFailed,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.inkMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            data: (items) => items.isEmpty
                                ? _EntriesPlaceholder(
                                    child: Text(
                                      strings.homeNoEntries,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: AppColors.inkMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  )
                                : _EntriesCard(
                                    entries: items,
                                    strings: strings,
                                  ),
                          ),
                        ],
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
}

class _Header extends StatelessWidget {
  const _Header({required this.name});

  final String? name;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: const BoxDecoration(
        color: AppColors.navyDeep,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Color(0x33141A26),
            blurRadius: 18,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Material(
            color: Colors.white.withValues(alpha: 0.1),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => context.go('/more'),
              child: const SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  Icons.person_outline_rounded,
                  size: 20,
                  color: AppColors.goldBright,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name?.isNotEmpty == true ? name! : kBusinessName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  size: 20,
                  color: Colors.white,
                ),
              ),
              Positioned(
                top: 9,
                right: 9,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.goldBright,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.navyDeep, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CashCard extends StatefulWidget {
  const _CashCard({
    required this.title,
    required this.amount,
    required this.date,
  });

  final String title;
  final Decimal amount;
  final String date;

  @override
  State<_CashCard> createState() => _CashCardState();
}

class _CashCardState extends State<_CashCard> {
  bool _hideBalance = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 186),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1A2233),
                      AppColors.navyDeep,
                      Color(0xFF0D111A),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              right: -32,
              top: -32,
              child: Container(
                width: 144,
                height: 144,
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    colors: [Color(0x33EB001B), Color(0x00EB001B)],
                    stops: [0, 1],
                  ),
                ),
              ),
            ),
            Positioned(
              right: 24,
              bottom: -40,
              child: Container(
                width: 128,
                height: 128,
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    colors: [Color(0x33F79E1B), Color(0x00F79E1B)],
                    stops: [0, 1],
                  ),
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
                        'assets/icons/home/cash-chip.svg',
                        width: 36,
                        height: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Today's Received Cash",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.title,
                              textDirection: ui.TextDirection.rtl,
                              style: const TextStyle(
                                color: AppColors.goldPale,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: Colors.white.withValues(alpha: 0.1),
                        shape: const CircleBorder(),
                        child: InkWell(
                          key: const ValueKey('toggleBalance'),
                          customBorder: const CircleBorder(),
                          onTap: () =>
                              setState(() => _hideBalance = !_hideBalance),
                          child: SizedBox(
                            width: 36,
                            height: 36,
                            child: Icon(
                              _hideBalance
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 17,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _hideBalance
                        ? 'Rs. ••••••'
                        : 'Rs. ${formatIndianNumber(widget.amount)}',
                    key: const ValueKey('homeCashBalance'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      height: 1,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Date',
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'تاریخ',
                                  textDirection: ui.TextDirection.rtl,
                                  style: TextStyle(
                                    color: AppColors.goldPale,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              widget.date,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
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
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.english, required this.urdu});

  final String english;
  final String urdu;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            english,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            urdu,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textDirection: ui.TextDirection.rtl,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _DashboardTile extends StatelessWidget {
  const _DashboardTile({
    required this.title,
    required this.subtitle,
    required this.iconPath,
    required this.onTap,
    this.minHeight = 116,
  });

  final String title;
  final String subtitle;
  final String iconPath;
  final VoidCallback onTap;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: BoxConstraints(minHeight: minHeight),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A1F2329),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
              BoxShadow(
                color: Colors.white,
                blurRadius: 2,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(iconPath, width: 46, height: 46),
              const SizedBox(height: 7),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 11,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: ui.TextDirection.rtl,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.inkMuted,
                  fontSize: 10,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OperationsGrid extends StatelessWidget {
  const _OperationsGrid({required this.strings});

  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        'Diesel',
        strings.homeBulkDiesel,
        'assets/icons/home/action-diesel.svg',
        '/operations?tab=1',
      ),
      (
        'Purchases',
        strings.homePurchases,
        'assets/icons/home/action-purchase.svg',
        '/operations?tab=0',
      ),
      (
        'Expenses',
        strings.homeExpenses,
        'assets/icons/home/action-expense.svg',
        '/operations?tab=2',
      ),
      (
        'Rate List',
        strings.homeRates,
        'assets/icons/home/action-rates.svg',
        '/deliveries/rates',
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: MediaQuery.sizeOf(context).width < 380 ? 1.3 : 1.55,
      children: [
        for (final action in actions)
          _DashboardTile(
            title: action.$1,
            subtitle: action.$2,
            iconPath: action.$3,
            onTap: () => context.push(action.$4),
            minHeight: 0,
          ),
      ],
    );
  }
}

class _EntriesCard extends StatefulWidget {
  const _EntriesCard({required this.entries, required this.strings});

  final List<HomeEntry> entries;
  final AppLocalizations strings;

  @override
  State<_EntriesCard> createState() => _EntriesCardState();
}

class _EntriesCardState extends State<_EntriesCard> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final visibleEntries = _showAll
        ? widget.entries
        : widget.entries.take(3).toList();

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A1F2329),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
          BoxShadow(color: Colors.white, blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        children: [
          for (var index = 0; index < visibleEntries.length; index++) ...[
            _EntryTile(entry: visibleEntries[index], strings: widget.strings),
            if (index < visibleEntries.length - 1)
              const Divider(
                height: 1,
                indent: 8,
                endIndent: 8,
                color: AppColors.surfaceSoft,
              ),
          ],
          if (widget.entries.length > 3) ...[
            const Divider(height: 1, color: AppColors.surfaceSoft),
            const SizedBox(height: 6),
            Material(
              color: AppColors.surfaceSoft.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                key: const ValueKey('toggleEntries'),
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _showAll = !_showAll),
                child: SizedBox(
                  width: double.infinity,
                  height: 38,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _showAll ? 'Show Less' : 'View All',
                        style: const TextStyle(
                          color: AppColors.charcoal,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _showAll
                            ? widget.strings.homeShowLessEntries
                            : widget.strings.homeAllEntries,
                        textDirection: ui.TextDirection.rtl,
                        style: const TextStyle(
                          color: AppColors.charcoal,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        _showAll
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 17,
                        color: AppColors.charcoal,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry, required this.strings});

  final HomeEntry entry;
  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) {
    final (
      iconPath,
      subtitle,
      amountColor,
      prefix,
      amountIcon,
    ) = switch (entry.type) {
      HomeEntryType.delivery => (
        'assets/icons/home/entry-delivery.svg',
        entry.book == 'dumper'
            ? strings.homeDumperBook
            : strings.homeGeneralBook,
        AppColors.ink,
        '',
        Icons.arrow_upward_rounded,
      ),
      HomeEntryType.payment => (
        'assets/icons/home/entry-payment.svg',
        strings.homePaymentReceived,
        const Color(0xFF15803D),
        '+',
        Icons.add_rounded,
      ),
      HomeEntryType.service => (
        'assets/icons/home/entry-debris.svg',
        strings.homeServiceEntry,
        AppColors.ink,
        '',
        Icons.arrow_upward_rounded,
      ),
      HomeEntryType.expense => (
        'assets/icons/home/entry-expense.svg',
        entry.subtitle.isNotEmpty ? entry.subtitle : strings.homeExpenseEntry,
        const Color(0xFFDC2626),
        '-',
        null,
      ),
      HomeEntryType.purchase => (
        'assets/icons/home/entry-purchase.svg',
        strings.homePurchaseEntry,
        const Color(0xFFDC2626),
        '-',
        null,
      ),
      HomeEntryType.diesel => (
        'assets/icons/home/entry-expense.svg',
        strings.homeDieselEntry,
        const Color(0xFFDC2626),
        '-',
        null,
      ),
      HomeEntryType.handover => (
        'assets/icons/home/entry-handover.svg',
        strings.homeHandoverEntry,
        AppColors.amberDark,
        '',
        Icons.swap_horiz_rounded,
      ),
    };
    final title = entry.title.isNotEmpty
        ? entry.title
        : switch (entry.type) {
            HomeEntryType.delivery => strings.homeDeliveryFallback,
            HomeEntryType.payment => strings.homePaymentReceived,
            HomeEntryType.service => strings.homeServiceEntry,
            HomeEntryType.expense => strings.homeExpenseEntry,
            HomeEntryType.purchase => strings.homePurchaseEntry,
            HomeEntryType.diesel => strings.homeDieselEntry,
            HomeEntryType.handover => strings.homeHandoverEntry,
          };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
      child: Row(
        children: [
          SvgPicture.asset(iconPath, width: 34, height: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: ui.TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: ui.TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: AppColors.inkMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (amountIcon != null)
                Icon(amountIcon, size: 14, color: amountColor),
              if (prefix.isNotEmpty)
                Text(
                  prefix,
                  style: TextStyle(
                    color: amountColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              Text(
                formatIndianNumber(entry.amount),
                textDirection: ui.TextDirection.ltr,
                style: TextStyle(
                  color: amountColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EntriesPlaceholder extends StatelessWidget {
  const _EntriesPlaceholder({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}

class _HomeError extends StatelessWidget {
  const _HomeError({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 38,
              color: AppColors.terracotta,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: Text(retryLabel)),
          ],
        ),
      ),
    );
  }
}
