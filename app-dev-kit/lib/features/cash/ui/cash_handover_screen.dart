// ignore: deprecated_member_use
import 'package:decimal/decimal.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../../../core/widgets/app_notification.dart';
import '../data/cash_repository.dart';

final cashRepositoryProvider = Provider<CashRepository>(
  (ref) => CashRepository(Supabase.instance.client),
);

class CashHandoverScreen extends ConsumerStatefulWidget {
  const CashHandoverScreen({super.key});

  @override
  ConsumerState<CashHandoverScreen> createState() => _CashHandoverScreenState();
}

class _CashHandoverScreenState extends ConsumerState<CashHandoverScreen> {
  List<CashAccount> _accounts = const [];
  String? _fromId;
  String? _toId;
  final _amount = TextEditingController();
  final _notes = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final accounts = await ref.read(cashRepositoryProvider).fetchAccounts();
      if (!mounted) return;
      setState(() {
        _accounts = accounts;
        _fromId = accounts.isNotEmpty ? accounts.first.id : null;
        _toId = accounts.length > 1 ? accounts[1].id : null;
        _loading = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError = 'Cash accounts load nahi huay: $error';
        });
      }
    }
  }

  Future<void> _save() async {
    final amount = Decimal.tryParse(_amount.text.trim());
    if (_fromId == null ||
        _toId == null ||
        amount == null ||
        amount.compareTo(Decimal.zero) <= 0 ||
        _fromId == _toId) {
      AppNotification.show(
        context,
        'Valid source, destination, and amount required.',
        type: AppNotificationType.warning,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final transferId = await ref
          .read(cashRepositoryProvider)
          .transfer(
            fromId: _fromId!,
            toId: _toId!,
            amount: amount,
            notes: _notes.text.trim(),
          );
      if (!mounted) return;
      _amount.clear();
      _notes.clear();
      await context.push('/cash/complete/$transferId');
      if (!mounted) return;
      await _load();
    } catch (error) {
      if (!mounted) return;
      AppNotification.show(
        context,
        'Cash handover save nahi hua: $error',
        type: AppNotificationType.error,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text('Cash Handover'),
        actions: [
          IconButton(
            tooltip: 'Handover history',
            onPressed: () => context.push('/cash/history'),
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: _loading
          ? SkeletonLoading(
              child: ListView(
                padding: EdgeInsets.all(16),
                physics: NeverScrollableScrollPhysics(),
                children: [
                  SkeletonCard(height: 170),
                  SizedBox(height: 16),
                  SkeletonCard(height: 110, radius: 16),
                  SizedBox(height: 16),
                  SkeletonCard(height: 160, radius: 16),
                ],
              ),
            )
          : _loadError != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_loadError!, textAlign: TextAlign.center),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _loading = true;
                        _loadError = null;
                      });
                      _load();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: _fromId,
                          decoration: const InputDecoration(
                            labelText: 'From',
                            filled: true,
                            fillColor: AppColors.surface,
                          ),
                          items: [
                            for (final account in _accounts)
                              DropdownMenuItem(
                                value: account.id,
                                child: Text(account.name),
                              ),
                          ],
                          onChanged: (value) => setState(() => _fromId = value),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _toId,
                          decoration: const InputDecoration(
                            labelText: 'To',
                            filled: true,
                            fillColor: AppColors.surface,
                          ),
                          items: [
                            for (final account in _accounts)
                              DropdownMenuItem(
                                value: account.id,
                                child: Text(account.name),
                              ),
                          ],
                          onChanged: (value) => setState(() => _toId = value),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _amount,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Amount',
                            prefixText: 'روپے ',
                            filled: true,
                            fillColor: AppColors.surface,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _notes,
                          decoration: const InputDecoration(
                            labelText: 'Notes',
                            filled: true,
                            fillColor: AppColors.surface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Save Handover'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (final account in _accounts)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(account.name),
                          Text(
                            formatMoney(account.balance),
                            style: const TextStyle(fontWeight: FontWeight.w800),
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
