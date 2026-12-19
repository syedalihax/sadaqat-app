import 'package:decimal/decimal.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../providers/customer_providers.dart';

class CustomerListScreen extends ConsumerStatefulWidget {
  const CustomerListScreen({super.key});

  @override
  ConsumerState<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends ConsumerState<CustomerListScreen> {
  String _query = '';
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final customers = ref.watch(customerListProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(customerListProvider);
          await ref.read(customerListProvider.future);
        },
        child: SafeArea(
          bottom: false,
          child: customers.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: MediaQuery.sizeOf(context).height * 0.35),
                const Center(child: Text('Customer list load nahi hui.')),
                Center(
                  child: TextButton(
                    onPressed: () => ref.invalidate(customerListProvider),
                    child: const Text('Retry'),
                  ),
                ),
              ],
            ),
            data: (items) {
              final filtered = items.where((item) {
                final matchesQuery =
                    item.name.toLowerCase().contains(_query.toLowerCase()) ||
                    item.phone.contains(_query);
                final matchesFilter =
                    _filter == 'all' ||
                    (_filter == 'debt' &&
                        item.balance.compareTo(Decimal.zero) > 0) ||
                    (_filter == 'settled' &&
                        item.balance.compareTo(Decimal.zero) <= 0);
                return matchesQuery && matchesFilter;
              }).toList();

              return Stack(
                children: [
                  ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                    children: [
                      _CustomerHeader(
                        onBack: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/home');
                          }
                        },
                        onRefresh: () => ref.invalidate(customerListProvider),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        onChanged: (value) => setState(() => _query = value),
                        decoration: InputDecoration(
                          hintText: 'Search customer... / کسٹمر تلاش کریں',
                          hintStyle: const TextStyle(
                            color: AppColors.inkMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: AppColors.inkMuted,
                          ),
                          filled: true,
                          fillColor: AppColors.surfaceCard,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.surfaceSoft,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.surfaceSoft,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.goldBright,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChip(
                              label: 'All',
                              selected: _filter == 'all',
                              onTap: () => setState(() => _filter = 'all'),
                            ),
                            const SizedBox(width: 8),
                            _FilterChip(
                              label: 'قرضدار',
                              urdu: true,
                              selected: _filter == 'debt',
                              onTap: () => setState(() => _filter = 'debt'),
                            ),
                            const SizedBox(width: 8),
                            _FilterChip(
                              label: 'ختم',
                              urdu: true,
                              selected: _filter == 'settled',
                              onTap: () => setState(() => _filter = 'settled'),
                            ),
                            const SizedBox(width: 8),
                            _FilterChip(
                              label: 'محفوظ',
                              urdu: true,
                              selected: false,
                              onTap: () => context.push('/customers/archive'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Customer List',
                              style: TextStyle(
                                color: AppColors.ink,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            'کسٹمرز فہرست',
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
                      if (filtered.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            'No customers found.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.inkMuted),
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x161F2329),
                                blurRadius: 18,
                                offset: Offset(0, 8),
                                spreadRadius: -8,
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              const Padding(
                                padding: EdgeInsets.fromLTRB(4, 4, 4, 8),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Active Projects',
                                        style: TextStyle(
                                          color: AppColors.inkMuted,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      'فعال پروجیکٹس',
                                      textDirection: TextDirection.rtl,
                                      style: TextStyle(
                                        color: AppColors.inkMuted,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              for (
                                var index = 0;
                                index < filtered.length;
                                index++
                              ) ...[
                                if (index > 0)
                                  const Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: AppColors.surfaceSoft,
                                  ),
                                InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () => context.push(
                                    '/customers/${filtered[index].id}',
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 7,
                                    ),
                                    child: Row(
                                      children: [
                                        _Avatar(index: index),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Directionality(
                                            textDirection: TextDirection.rtl,
                                            child: Text(
                                              filtered[index].name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.ink,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              'Rs. ${formatIndianNumber(filtered[index].balance)}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800,
                                                color:
                                                    filtered[index].balance
                                                            .compareTo(
                                                              Decimal.zero,
                                                            ) >
                                                        0
                                                    ? const Color(0xFFDC2626)
                                                    : const Color(0xFF15803D),
                                              ),
                                            ),
                                            Text(
                                              filtered[index].balance.compareTo(
                                                        Decimal.zero,
                                                      ) >
                                                      0
                                                  ? 'قرضدار'
                                                  : 'ختم حساب',
                                              textDirection: TextDirection.rtl,
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.inkMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                    ],
                  ),
                  Positioned(
                    right: 16,
                    bottom: 16,
                    child: Material(
                      color: AppColors.navyMid,
                      shape: const CircleBorder(),
                      elevation: 8,
                      shadowColor: const Color(0x55141A26),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => context.push('/customers/new'),
                        child: const SizedBox(
                          width: 64,
                          height: 64,
                          child: Icon(
                            Icons.person_add_alt_1_rounded,
                            color: AppColors.goldBright,
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CustomerHeader extends StatelessWidget {
  const _CustomerHeader({required this.onBack, required this.onRefresh});

  final VoidCallback onBack;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(-16, 0, -16, 0),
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
          onPressed: onBack,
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
                'Customers',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'کسٹمرز',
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
          tooltip: 'Refresh',
          onPressed: onRefresh,
          style: IconButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            fixedSize: const Size(40, 40),
            padding: EdgeInsets.zero,
          ),
          icon: const Stack(
            clipBehavior: Clip.none,
            children: [
              Center(
                child: Icon(
                  Icons.notifications_none_rounded,
                  size: 22,
                  color: Colors.white,
                ),
              ),
              Positioned(
                right: 1,
                top: 1,
                child: SizedBox(
                  width: 8,
                  height: 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.goldBright,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
      backgroundColor: selected ? AppColors.navyDeep : AppColors.surfaceCard,
      foregroundColor: selected ? Colors.white : AppColors.inkMuted,
      side: BorderSide.none,
      minimumSize: const Size(0, 34),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      shape: const StadiumBorder(),
      textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
    ),
    child: Text(
      label,
      textDirection: urdu ? TextDirection.rtl : TextDirection.ltr,
    ),
  );
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    const colors = <Color>[
      Color(0xFFB53B1A),
      AppColors.charcoal,
      AppColors.amberDark,
      Color(0xFF15803D),
    ];
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: colors[index % colors.length],
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.person_rounded, color: Colors.white, size: 20),
    );
  }
}
