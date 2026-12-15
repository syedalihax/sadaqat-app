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
                _OutstandingCard(
                  title: strings.homeOutstanding,
                  amount: data.customerOutstandingTotal,
                ),
                const SizedBox(height: 16),
                _SectionTitle(title: strings.homeCashCustody),
                const SizedBox(height: 8),
                _CashGrid(
                  accounts: data.cashAccounts,
                  emptyText: strings.homeNoCashAccounts,
                ),
                const SizedBox(height: 16),
                _SectionTitle(title: strings.homeQuickActions),
                const SizedBox(height: 8),
                _QuickActionsGrid(strings: strings),
                const SizedBox(height: 16),
                _SectionTitle(title: strings.homeTodayEntries),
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
                      : Column(
                          children: [
                            for (final entry in items) ...[
                              _EntryTile(entry: entry, strings: strings),
                              const SizedBox(height: 8),
                            ],
                          ],
                        ),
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

class _HeroCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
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
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            formatMoney(amount),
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
                  text: countLabel,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroMini(
                  icon: Icons.local_shipping_outlined,
                  text: deliveryLabel,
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
      height: 44,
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

class _OutstandingCard extends StatelessWidget {
  const _OutstandingCard({required this.title, required this.amount});

  final String title;
  final Decimal amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 92,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.terracotta,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x57B53B1A),
            blurRadius: 28,
            offset: Offset(0, 14),
            spreadRadius: -8,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                height: 1.25,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            formatMoney(amount),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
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

class _CashGrid extends StatelessWidget {
  const _CashGrid({required this.accounts, required this.emptyText});

  final List<CashAccountSummary> accounts;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    if (accounts.isEmpty) {
      return _EmptyCard(text: emptyText);
    }
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.5,
      children: [
        for (final account in accounts)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: account.kind == 'driver'
                  ? AppColors.terracotta
                  : AppColors.charcoal,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  account.kind == 'driver'
                      ? AppLocalizations.of(context).homeDriverCash
                      : AppLocalizations.of(context).homeOwnerCash,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  formatMoney(account.balance),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({required this.strings});

  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) {
    final actions = [
      (strings.navCustomers, Icons.people_outline, '/customers'),
      (strings.navGeneral, Icons.menu_book_outlined, '/general'),
      (strings.navDumper, Icons.local_shipping_outlined, '/dumper'),
      (strings.navMore, Icons.grid_view_outlined, '/more'),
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
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => context.go(action.$3),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Icon(action.$2, color: AppColors.tealBrand),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        action.$1,
                        style: const TextStyle(
                          fontSize: 13,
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

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry, required this.strings});

  final HomeEntry entry;
  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A1F2329),
            blurRadius: 16,
            offset: Offset(0, 6),
            spreadRadius: -8,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: entry.isPayment
                  ? AppColors.tealClay
                  : AppColors.terracottaClay,
              shape: BoxShape.circle,
            ),
            child: Icon(
              entry.isPayment
                  ? Icons.payments_outlined
                  : Icons.local_shipping_outlined,
              size: 20,
              color: entry.isPayment
                  ? AppColors.tealBrand
                  : AppColors.terracotta,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title == 'Delivery'
                      ? strings.homeDeliveryFallback
                      : entry.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  entry.isPayment
                      ? strings.homePaymentReceived
                      : entry.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${entry.isPayment ? '+' : '-'} ${formatMoney(entry.amount)}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: entry.isPayment
                  ? AppColors.tealBrand
                  : AppColors.terracotta,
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
