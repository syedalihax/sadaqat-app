// ignore: deprecated_member_use
import 'package:flutter/material.dart';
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
    if (currentLocation.startsWith('/dumper')) return 1;
    if (currentLocation.startsWith('/general')) return 2;
    if (currentLocation.startsWith('/customers')) {
      return 3;
    }
    if (currentLocation.startsWith('/more') ||
        currentLocation.startsWith('/cash') ||
        currentLocation.startsWith('/operations') ||
        currentLocation.startsWith('/services') ||
        currentLocation.startsWith('/reports') ||
        currentLocation.startsWith('/yard-settings') ||
        currentLocation.startsWith('/backup')) {
      return 4;
    }
    return 0;
  }

  void _navigate(BuildContext context, int index) {
    const paths = ['/home', '/dumper', '/general', '/customers', '/more'];
    context.go(paths[index]);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceCard,
          boxShadow: [
            BoxShadow(
              color: Color(0x1F1F2329),
              blurRadius: 18,
              offset: Offset(0, -4),
              spreadRadius: -8,
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: NavigationBar(
            height: 68,
            selectedIndex: _selectedIndex,
            backgroundColor: AppColors.surfaceCard,
            indicatorColor: AppColors.tealClay,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            onDestinationSelected: (index) => _navigate(context, index),
            destinations: [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: strings.navHome,
              ),
              NavigationDestination(
                icon: Icon(Icons.local_shipping_outlined),
                selectedIcon: Icon(Icons.local_shipping),
                label: strings.navDumper,
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: strings.navGeneral,
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people),
                label: strings.navCustomers,
              ),
              NavigationDestination(
                icon: Icon(Icons.grid_view_outlined),
                selectedIcon: Icon(Icons.grid_view),
                label: strings.navMore,
              ),
            ],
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
            onPressed: () => context.push('/services'),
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
