// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
    if (currentLocation.startsWith('/customers') ||
        currentLocation.startsWith('/ledger')) {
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
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.local_shipping_outlined),
                selectedIcon: Icon(Icons.local_shipping),
                label: 'Dumper',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'General',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people),
                label: 'Customers',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'More',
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text('Kya aap login se bahar jana chahte hain?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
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
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('More', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.push('/cash'),
            child: const Text('Cash Handover'),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => context.push('/operations'),
            child: const Text('Purchases / Diesel / Expenses'),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => context.push('/services'),
            child: const Text('Services / Projects'),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => context.push('/reports'),
            child: const Text('Reports'),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => context.push('/yard-settings'),
            child: const Text('Vehicles / Brick Marks'),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => context.push('/backup'),
            child: const Text('CSV Backup'),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => _confirmLogout(context, ref),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.terracotta,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
