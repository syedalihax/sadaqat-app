// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../data/customer.dart';
import '../providers/customer_providers.dart';

class CustomerAccountScreen extends ConsumerStatefulWidget {
  const CustomerAccountScreen({super.key, required this.customerId});

  final String customerId;

  @override
  ConsumerState<CustomerAccountScreen> createState() =>
      _CustomerAccountScreenState();
}

class _CustomerAccountScreenState extends ConsumerState<CustomerAccountScreen> {
  bool _balanceVisible = true;

  @override
  Widget build(BuildContext context) {
    final customer = ref.watch(customerProvider(widget.customerId));
    final entries = ref.watch(customerEntriesProvider(widget.customerId));

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: customer.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) =>
              const Center(child: Text('Customer account load nahi hua.')),
          data: (item) {
            if (item == null) {
              return const Center(child: Text('Customer not found.'));
            }
            return SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _CustomerDetailHeader(
                    name: item.name,
                    onBack: () => context.pop(),
                    onEdit: () =>
                        context.push('/customers/${widget.customerId}/edit'),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      children: [
                        _BalanceCard(
                          name: item.name,
                          balance: formatIndianNumber(item.balance),
                          visible: _balanceVisible,
                          onToggle: () => setState(
                            () => _balanceVisible = !_balanceVisible,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _DetailAction(
                                english: 'Receive Payment',
                                urdu: 'پیسہ وصول',
                                icon: Icons.account_balance_wallet_outlined,
                                badge: Icons.south_east_rounded,
                                onTap: () => context.push(
                                  '/payments/new?customerId=${widget.customerId}',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _DetailAction(
                                english: 'Generate Bill',
                                urdu: 'بل بنائیں',
                                icon: Icons.receipt_long_outlined,
                                badge: Icons.verified_outlined,
                                onTap: () =>
                                    context.push('/bills/${widget.customerId}'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        const _DetailSectionHeading(),
                        const SizedBox(height: 10),
                        entries.when(
                          loading: () => const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: CircularProgressIndicator(),
                            ),
                          ),
                          error: (error, stackTrace) =>
                              const Text('Account history load nahi hui.'),
                          data: (items) => _RecentEntries(
                            items: items,
                            onViewAll: () => context.push(
                              '/customers/${widget.customerId}/history',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CustomerDetailHeader extends StatelessWidget {
  const _CustomerDetailHeader({
    required this.name,
    required this.onBack,
    required this.onEdit,
  });

  final String name;
  final VoidCallback onBack;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => Container(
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
        _HeaderButton(icon: Icons.arrow_back_ios_new_rounded, onTap: onBack),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 8),
        _HeaderButton(icon: Icons.edit_outlined, onTap: onEdit),
        const SizedBox(width: 6),
        _HeaderButton(
          icon: Icons.chat_rounded,
          color: const Color(0xFF4ADE80),
          onTap: () {},
        ),
        const SizedBox(width: 6),
        _HeaderButton(icon: Icons.phone_outlined, onTap: () {}),
      ],
    ),
  );
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.icon,
    required this.onTap,
    this.color = Colors.white,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: 0.1),
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Icon(icon, color: color, size: 22),
      ),
    ),
  );
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.name,
    required this.balance,
    required this.visible,
    required this.onToggle,
  });

  final String name;
  final String balance;
  final bool visible;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFB53B1A), Color(0xFF922B10), Color(0xFF6B1C08)],
      ),
      borderRadius: BorderRadius.circular(24),
      boxShadow: const [
        BoxShadow(
          color: Color(0x4DB53B1A),
          blurRadius: 24,
          offset: Offset(0, 12),
        ),
      ],
    ),
    child: Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'کار: گلبرگ پلازہ',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                visible ? balance : '••••••',
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'قرضدار',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Material(
                color: Colors.black.withValues(alpha: 0.25),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onToggle,
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      visible
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.15)),
          const SizedBox(height: 10),
          const Directionality(
            textDirection: TextDirection.rtl,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '1 مہینے کا بل باقی',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'آخری ادائیگی: 09 دسمبر',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _DetailAction extends StatelessWidget {
  const _DetailAction({
    required this.english,
    required this.urdu,
    required this.icon,
    required this.badge,
    required this.onTap,
  });

  final String english;
  final String urdu;
  final IconData icon;
  final IconData badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surfaceCard,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 110,
        decoration: BoxDecoration(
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, size: 34, color: AppColors.amberDark),
                Positioned(
                  right: -8,
                  top: -8,
                  child: CircleAvatar(
                    radius: 8,
                    backgroundColor: AppColors.cashIn,
                    child: Icon(badge, size: 10, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              english,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              urdu,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                color: AppColors.inkMuted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _DetailSectionHeading extends StatelessWidget {
  const _DetailSectionHeading();

  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Expanded(
        child: Text(
          'Records & Date',
          style: TextStyle(
            color: AppColors.ink,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      Text(
        'کھاتہ و تاریخ',
        textDirection: TextDirection.rtl,
        style: TextStyle(
          color: AppColors.ink,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}

class _RecentEntries extends StatelessWidget {
  const _RecentEntries({required this.items, required this.onViewAll});

  final List<CustomerAccountEntry> items;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) => Column(
    children: [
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
            for (var index = 0; index < items.take(5).length; index++) ...[
              if (index > 0)
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.surfaceSoft,
                ),
              _RecentEntryTile(entry: items[index]),
            ],
          ],
        ),
      ),
      const SizedBox(height: 10),
      SizedBox(
        width: double.infinity,
        height: 44,
        child: OutlinedButton(
          onPressed: onViewAll,
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.surfaceCard,
            foregroundColor: AppColors.navyDeep,
            side: BorderSide.none,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: const Text(
            'View All  سب دیکھیں',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ),
    ],
  );
}

class _RecentEntryTile extends StatelessWidget {
  const _RecentEntryTile({required this.entry});

  final CustomerAccountEntry entry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    child: Row(
      children: [
        Icon(
          entry.isPayment
              ? Icons.account_balance_wallet_outlined
              : Icons.local_shipping_outlined,
          size: 28,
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
                  entry.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  entry.subtitle,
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
