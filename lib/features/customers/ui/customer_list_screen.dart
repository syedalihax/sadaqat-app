import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthException, AuthRetryableFetchException;

import '../../../core/money.dart';
import '../../offline_queue/providers/pending_entry_providers.dart';
import '../providers/customer_account_providers.dart';
import '../data/customer_balance.dart';
import '../providers/customer_providers.dart';

class CustomerListScreen extends ConsumerStatefulWidget {
  const CustomerListScreen({
    super.key,
    required this.onSignOut,
    required this.onAddCustomer,
    required this.onEditCustomer,
    this.onAddDelivery,
    this.onOpenRateList,
    this.onOpenReports,
    this.onOpenBackup,
    this.onOpenAccount,
  });

  final Future<void> Function() onSignOut;
  final Future<bool?> Function() onAddCustomer;
  final Future<bool?> Function(CustomerBalance customer) onEditCustomer;
  final Future<void> Function()? onAddDelivery;
  final Future<void> Function()? onOpenRateList;
  final Future<void> Function()? onOpenReports;
  final Future<void> Function()? onOpenBackup;
  final Future<void> Function(CustomerBalance customer)? onOpenAccount;

  @override
  ConsumerState<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends ConsumerState<CustomerListScreen>
    with WidgetsBindingObserver {
  final _searchController = TextEditingController();
  bool _isSigningOut = false;
  bool _isSyncingQueue = false;
  int _pendingEntryCount = 0;
  String? _pendingEntryMessage;
  String? _signOutError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_syncPendingEntries());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_syncPendingEntries());
    }
  }

  Future<void> _syncPendingEntries() async {
    if (_isSyncingQueue) return;
    setState(() => _isSyncingQueue = true);
    try {
      final result = await ref
          .read(pendingEntrySyncServiceProvider)
          .syncPending();
      if (!mounted) return;
      setState(() {
        _pendingEntryCount = result.pendingCount;
        _pendingEntryMessage = result.message;
      });
      ref.invalidate(pendingEntryCountProvider);
      if (result.syncedCount > 0) {
        ref.invalidate(activeCustomersProvider);
        ref.invalidate(customerAccountProvider);
        ref.invalidate(customerAccountDateRangeProvider);
      }
      if (result.syncedCount > 0 && result.pendingCount == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${result.syncedCount} saved '
              '${result.syncedCount == 1 ? 'entry' : 'entries'} synced.',
            ),
          ),
        );
      }
    } on PlatformException {
      if (mounted) {
        setState(() {
          _pendingEntryMessage =
              'Could not read saved entries. They are kept on this phone.';
        });
      }
    } on FormatException {
      if (mounted) {
        setState(() {
          _pendingEntryMessage =
              'Saved entries have an invalid format. Contact the app owner.';
        });
      }
    } finally {
      if (mounted) setState(() => _isSyncingQueue = false);
    }
  }

  Future<void> _signOut() async {
    setState(() {
      _isSigningOut = true;
      _signOutError = null;
    });

    try {
      await widget.onSignOut();
    } on AuthRetryableFetchException {
      _showSignOutError(
        'No internet connection. Check your internet and try again.',
      );
    } on AuthException {
      _showSignOutError('Could not log out. Please try again.');
    } on IOException {
      _showSignOutError(
        'No internet connection. Check your internet and try again.',
      );
    } on TimeoutException {
      _showSignOutError('Logout took too long. Try again.');
    } finally {
      if (mounted) {
        setState(() => _isSigningOut = false);
      }
    }
  }

  void _showSignOutError(String message) {
    if (mounted) {
      setState(() => _signOutError = message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customers = ref.watch(activeCustomersProvider);
    final pendingEntryCount = ref
        .watch(pendingEntryCountProvider)
        .when(
          data: (count) => count,
          loading: () => _pendingEntryCount,
          error: (error, stackTrace) => _pendingEntryCount,
        );
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customers'),
        actions: [
          if (widget.onAddDelivery != null)
            IconButton(
              tooltip: 'Add delivery',
              onPressed: widget.onAddDelivery,
              icon: const Icon(Icons.local_shipping_outlined),
            ),
          if (widget.onOpenRateList != null)
            IconButton(
              tooltip: 'Rate list',
              onPressed: widget.onOpenRateList,
              icon: const Icon(Icons.price_change_outlined),
            ),
          if (widget.onOpenReports != null)
            IconButton(
              key: const Key('openReportsButton'),
              tooltip: 'Reports',
              onPressed: widget.onOpenReports,
              icon: const Icon(Icons.assessment_outlined),
            ),
          if (widget.onOpenBackup != null)
            IconButton(
              key: const Key('openCsvBackupButton'),
              tooltip: 'CSV backup',
              onPressed: widget.onOpenBackup,
              icon: const Icon(Icons.download_outlined),
            ),
          IconButton(
            tooltip: 'Log out',
            onPressed: _isSigningOut ? null : _signOut,
            icon: _isSigningOut
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCustomer,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add customer'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              key: const Key('customerSearchField'),
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Search by customer name',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear),
                      ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          if (_signOutError != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                _signOutError!,
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          if (pendingEntryCount > 0 || _pendingEntryMessage != null)
            Card(
              key: const Key('pendingEntryBanner'),
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (pendingEntryCount > 0)
                            Text(
                              '$pendingEntryCount saved '
                              '${pendingEntryCount == 1 ? 'entry' : 'entries'} '
                              'waiting to sync.',
                            ),
                          if (_pendingEntryMessage != null)
                            Text(_pendingEntryMessage!),
                        ],
                      ),
                    ),
                    TextButton(
                      key: const Key('syncPendingEntriesButton'),
                      onPressed: _isSyncingQueue ? null : _syncPendingEntries,
                      child: _isSyncingQueue
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Sync now'),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: KeyedSubtree(
              key: ValueKey(keyboardVisible),
              child: customers.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => _LoadError(
                  onRetry: () => ref.invalidate(activeCustomersProvider),
                ),
                data: _buildCustomerList,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerList(List<CustomerBalance> customers) {
    if (customers.isEmpty) {
      return const Center(child: Text('No customers yet.'));
    }

    final query = _searchController.text.trim().toLowerCase();
    final filteredCustomers = query.isEmpty
        ? customers
        : customers
              .where((customer) => customer.name.toLowerCase().contains(query))
              .toList(growable: false);

    if (filteredCustomers.isEmpty) {
      return const Center(child: Text('No matching customers.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      itemCount: filteredCustomers.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final customer = filteredCustomers[index];
        return _CustomerCard(
          customer: customer,
          onOpenAccount: widget.onOpenAccount == null
              ? null
              : () => _openAccount(customer),
          onEdit: () => _editCustomer(customer),
        );
      },
    );
  }

  Future<void> _addCustomer() async {
    final saved = await widget.onAddCustomer();
    if (saved == true && mounted) {
      ref.invalidate(activeCustomersProvider);
    }
  }

  Future<void> _editCustomer(CustomerBalance customer) async {
    final saved = await widget.onEditCustomer(customer);
    if (saved == true && mounted) {
      ref.invalidate(activeCustomersProvider);
    }
  }

  Future<void> _openAccount(CustomerBalance customer) async {
    await widget.onOpenAccount?.call(customer);
  }
}

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({
    required this.customer,
    required this.onEdit,
    required this.onOpenAccount,
  });

  final CustomerBalance customer;
  final VoidCallback onEdit;
  final VoidCallback? onOpenAccount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: onOpenAccount,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(customer.name, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Text(
                      'Balance: ${formatMoney(customer.balance)}',
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit customer',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Could not load customers. Check your internet and try again.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
