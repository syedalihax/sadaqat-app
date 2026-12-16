// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:decimal/decimal.dart';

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

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(homeDashboardProvider);
          ref.invalidate(homeEntriesProvider);
          ref.invalidate(homeDisplayNameProvider);
          await Future.wait([
            ref.read(homeDashboardProvider.future),
            ref.read(homeEntriesProvider.future),
          ]);
        },
        child: SafeArea(
          child: summary.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => _HomeError(
              message: strings.homeDashboardFailed,
              retryLabel: strings.retry,
              onRetry: () => ref.invalidate(homeDashboardProvider),
            ),
            data: (data) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              children: [
                _Header(
                  name: displayName.when(
                    data: (name) => name,
                    loading: () => null,
                    error: (error, stackTrace) => null,
                  ),
                  date: formatUrduDate(DateTime.now()),
                ),
                const SizedBox(height: 16),
                _HeroCard(
                  title: strings.homeCashTitle,
                  amount: data.todayPaymentsTotal,
                  countLabel: strings.homePaymentsCount(
                    data.todayPaymentsCount,
                  ),
                  deliveryLabel: strings.homeDeliveriesCount(
                    data.todayDeliveriesCount,
                  ),
                ),
                const SizedBox(height: 16),
                _SectionTitle(title: strings.homeBooks),
                const SizedBox(height: 10),
                _DumperBookCard(
                  trips: data.todayDumperDeliveriesCount,
                  driverCash: data.driverCashBalance,
                  onTap: () => context.go('/dumper'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _BookSummaryCard(
                        title: strings.homeGeneralBook,
                        subtitle:
                            '${data.todayGeneralDeliveriesCount} ${strings.homeTripsLabel} · '
                            '${data.todayGeneralServicesCount} ${strings.homeServicesLabel}',
                        icon: Icons.menu_book_outlined,
                        background: AppColors.charcoal,
                        foreground: Colors.white,
                        iconBackground: AppColors.surfaceCard,
                        iconForeground: AppColors.charcoal,
                        onTap: () => context.go('/general'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _BookSummaryCard(
                        title: strings.homeCustomerBook,
                        subtitle: strings.homeActiveAccounts(
                          data.activeCustomersCount,
                        ),
                        icon: Icons.contact_page_outlined,
                        background: AppColors.amberClay,
                        foreground: AppColors.ink,
                        iconBackground: AppColors.charcoal,
                        iconForeground: Colors.white,
                        subtitleColor: AppColors.amberDark,
                        onTap: () => context.go('/customers'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _SectionTitle(title: strings.homeOperationsTitle),
                const SizedBox(height: 10),
                _QuickActionsGrid(strings: strings),
                const SizedBox(height: 16),
                _SectionTitle(title: strings.homeTodayVehicles),
                const SizedBox(height: 10),
                _VehicleCountsRow(
                  dumperCount: data.vehicleCounts['dumper'] ?? 0,
                  tractorCount: data.vehicleCounts['tractor'] ?? 0,
                  loaderCount: data.vehicleCounts['loader'] ?? 0,
                  strings: strings,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _SectionTitle(title: strings.homeTodayEntries),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        strings.homeAllEntries,
                        style: const TextStyle(
                          color: AppColors.tealBrand,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                entries.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (error, stackTrace) =>
                      _EmptyCard(text: strings.homeEntriesLoadFailed),
                  data: (items) => items.isEmpty
                      ? _EmptyCard(text: strings.homeNoEntries)
                      : _EntriesCard(entries: items, strings: strings),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.date});

  final String? name;
  final String date;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.inkMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                name?.isNotEmpty == true ? name! : kBusinessName,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: AppColors.surfaceCard,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0x261F2329),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.notifications_none,
            color: AppColors.ink,
            size: 20,
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatefulWidget {
  const _HeroCard({
    required this.title,
    required this.amount,
    required this.countLabel,
    required this.deliveryLabel,
  });

  final String title;
  final Decimal amount;
  final String countLabel;
  final String deliveryLabel;

  @override
  State<_HeroCard> createState() => _HeroCardState();
}

class _HeroCardState extends State<_HeroCard> {
  bool _hideBalance = false;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.tealBrand,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x5C0B7A65),
            blurRadius: 28,
            offset: Offset(0, 14),
            spreadRadius: -8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: const Color(0x33000000),
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => setState(() => _hideBalance = !_hideBalance),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _hideBalance
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 15,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _hideBalance
                              ? strings.homeShowBalance
                              : strings.homeHideBalance,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _hideBalance ? 'روپے ••••••' : formatMoney(widget.amount),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              height: 1,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _HeroMini(
                  icon: Icons.payments_outlined,
                  text: widget.countLabel,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroMini(
                  icon: Icons.local_shipping_outlined,
                  text: widget.deliveryLabel,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMini extends StatelessWidget {
  const _HeroMini({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0x33000000),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: Colors.white),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DumperBookCard extends StatelessWidget {
  const _DumperBookCard({
    required this.trips,
    required this.driverCash,
    required this.onTap,
  });

  final int trips;
  final Decimal driverCash;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Material(
      color: AppColors.terracotta,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.local_shipping_outlined,
                      color: AppColors.terracotta,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      strings.homeDumperBook,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: Color(0x33000000),
                      shape: BoxShape.circle,
                    ),
                    child: const Directionality(
                      textDirection: TextDirection.ltr,
                      child: Icon(
                        Icons.arrow_back,
                        size: 17,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _DumperStat(
                      title: strings.homeTodayTrips,
                      value: strings.homeLoadsCount(trips),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DumperStat(
                      title: strings.homeDriverCashLabel,
                      value: formatMoney(driverCash),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DumperStat extends StatelessWidget {
  const _DumperStat({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 66),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0x33000000),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xD9FFFFFF),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _BookSummaryCard extends StatelessWidget {
  const _BookSummaryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.iconBackground,
    required this.iconForeground,
    required this.onTap,
    this.subtitleColor,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color background;
  final Color foreground;
  final Color iconBackground;
  final Color iconForeground;
  final Color? subtitleColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 124),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1F1F2329),
                blurRadius: 20,
                offset: Offset(0, 8),
                spreadRadius: -8,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: iconBackground,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 21, color: iconForeground),
                  ),
                  Icon(Icons.chevron_left, size: 19, color: foreground),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: foreground,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: subtitleColor ?? foreground.withValues(alpha: 0.85),
                  fontSize: 10,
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _VehicleCountsRow extends StatelessWidget {
  const _VehicleCountsRow({
    required this.dumperCount,
    required this.tractorCount,
    required this.loaderCount,
    required this.strings,
  });

  final int dumperCount;
  final int tractorCount;
  final int loaderCount;
  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _VehicleCountCard(
            label: strings.navDumper,
            count: dumperCount,
            icon: Icons.local_shipping_outlined,
            color: AppColors.terracotta,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _VehicleCountCard(
            label: strings.homeTractor,
            count: tractorCount,
            icon: Icons.agriculture,
            color: AppColors.tealBrand,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _VehicleCountCard(
            label: strings.homeLoader,
            count: loaderCount,
            icon: Icons.precision_manufacturing_outlined,
            color: AppColors.amberDark,
          ),
        ),
      ],
    );
  }
}

class _VehicleCountCard extends StatelessWidget {
  const _VehicleCountCard({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
  });

  final String label;
  final int count;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F1F2329),
            blurRadius: 18,
            offset: Offset(0, 7),
            spreadRadius: -8,
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            count.toString(),
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({required this.strings});

  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        strings.homeBulkDiesel,
        Icons.local_gas_station,
        '/operations?tab=1',
        AppColors.terracottaClay,
        AppColors.terracotta,
      ),
      (
        strings.homePurchases,
        Icons.inventory_2_outlined,
        '/operations?tab=0',
        AppColors.amberClay,
        AppColors.amberDark,
      ),
      (
        strings.homeExpenses,
        Icons.build_outlined,
        '/operations?tab=2',
        AppColors.tealClay,
        AppColors.tealBrand,
      ),
      (
        strings.homeRates,
        Icons.sell_outlined,
        '/deliveries/rates',
        AppColors.surfaceSoft,
        AppColors.charcoal,
      ),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.5,
      children: [
        for (final action in actions)
          Material(
            color: action.$4,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => context.push(action.$3),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: action.$5,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(action.$2, size: 20, color: Colors.white),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        action.$1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _EntriesCard extends StatelessWidget {
  const _EntriesCard({required this.entries, required this.strings});

  final List<HomeEntry> entries;
  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F1F2329),
            blurRadius: 22,
            offset: Offset(0, 9),
            spreadRadius: -8,
          ),
        ],
      ),
      child: Column(
        children: [
          for (var index = 0; index < entries.length; index++) ...[
            _EntryTile(entry: entries[index], strings: strings),
            if (index < entries.length - 1)
              const Divider(
                height: 1,
                indent: 12,
                endIndent: 12,
                color: AppColors.surface,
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
    final title = entry.isPayment
        ? entry.title.isEmpty
              ? strings.homePaymentReceived
              : '${entry.title} · ${strings.homePaymentReceived}'
        : [
            if (entry.title.isNotEmpty) entry.title,
            if (entry.subtitle.isNotEmpty) entry.subtitle,
          ].join(' · ');
    final subtitle = entry.isPayment
        ? formatUrduTime(entry.occurredAt)
        : '${entry.book == 'dumper' ? strings.homeDumperBook : strings.homeGeneralBook}'
              ' · ${formatUrduTime(entry.occurredAt)}';
    final iconColor = entry.isPayment
        ? AppColors.tealBrand
        : entry.book == 'dumper'
        ? AppColors.terracotta
        : AppColors.amberDark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: iconColor, shape: BoxShape.circle),
            child: Icon(
              entry.isPayment
                  ? Icons.payments_outlined
                  : entry.book == 'dumper'
                  ? Icons.local_shipping_outlined
                  : Icons.agriculture,
              size: 19,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.isEmpty ? strings.homeDeliveryFallback : title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${entry.isPayment ? '+ ' : ''}${formatMoney(entry.amount)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: entry.isPayment ? AppColors.tealBrand : AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: AppColors.inkMuted),
        textAlign: TextAlign.center,
      ),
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
            const Icon(Icons.cloud_off_outlined, size: 40),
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
