// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/generated/app_localizations.dart';
import '../core/theme/app_colors.dart';
import '../features/auth/providers/auth_providers.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.currentLocation,
    required this.child,
  });

  final String currentLocation;
  final Widget child;

  int get _selectedIndex {
    if (currentLocation.startsWith('/dumper') ||
        currentLocation.startsWith('/general')) {
      return -1;
    }
    if (currentLocation.startsWith('/cash')) return 1;
    if (currentLocation.startsWith('/payments')) return 2;
    if (currentLocation.startsWith('/more')) return 3;
    return 0;
  }

  void _navigate(BuildContext context, int index) {
    const paths = ['/home', '/cash', '/payments/new', '/more'];
    context.go(paths[index]);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.navyDeep,
          boxShadow: [
            BoxShadow(
              color: Color(0x4D141A26),
              blurRadius: 20,
              offset: Offset(0, -6),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  _NavigationItem(
                    label: 'Home',
                    urduLabel: strings.navHome,
                    icon: Icons.home_filled,
                    selected: _selectedIndex == 0,
                    onTap: () => _navigate(context, 0),
                  ),
                  _NavigationItem(
                    label: 'Handover',
                    urduLabel: strings.navHandover,
                    icon: Icons.swap_horiz_rounded,
                    selected: _selectedIndex == 1,
                    onTap: () => _navigate(context, 1),
                  ),
                  _NavigationItem(
                    label: 'Payment',
                    urduLabel: strings.navPayment,
                    icon: Icons.account_balance_wallet_outlined,
                    selected: _selectedIndex == 2,
                    onTap: () => _navigate(context, 2),
                  ),
                  _NavigationItem(
                    label: 'More',
                    urduLabel: strings.navMore,
                    icon: Icons.more_horiz_rounded,
                    iconAsset: 'assets/icons/home/nav-more.svg',
                    selected: _selectedIndex == 3,
                    onTap: () => _navigate(context, 3),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.label,
    required this.urduLabel,
    required this.icon,
    this.iconAsset,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String urduLabel;
  final IconData icon;
  final String? iconAsset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.goldBright : Colors.white60;
    final iconPath = iconAsset;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: '$label, $urduLabel',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (iconPath == null)
                  Icon(icon, size: 20, color: color)
                else
                  SvgPicture.asset(
                    iconPath,
                    width: 20,
                    height: 20,
                    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                  ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                  ),
                ),
                Text(
                  urduLabel,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    color: color,
                    fontSize: 9,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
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

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final strings = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.logoutTitle),
        content: Text(strings.logoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.logout),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authRepositoryProvider).signOut();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            strings.moreTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.push('/cash'),
            child: Text(strings.menuCashHandover),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => context.push('/cash/history'),
            child: Text(strings.menuCashHistory),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => context.push('/operations'),
            child: Text(strings.menuOperations),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => context.push('/operations/history'),
            child: Text(strings.menuOperationsHistory),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => context.push('/services'),
            child: Text(strings.menuServices),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => context.push('/services?tab=1'),
            child: Text(strings.menuProjects),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => context.push('/reports'),
            child: Text(strings.menuReports),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => context.push('/yard-settings'),
            child: Text(strings.menuYardSettings),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => context.push('/backup'),
            child: Text(strings.menuBackup),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => _confirmLogout(context, ref),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.terracotta,
            ),
            child: Text(strings.logout),
          ),
        ],
      ),
    );
  }
}
