// ignore: deprecated_member_use
import 'package:decimal/decimal.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../../../core/widgets/app_notification.dart';
import '../data/payment_repository.dart';

class PaymentCompleteScreen extends StatefulWidget {
  const PaymentCompleteScreen({super.key, required this.paymentId});

  final String paymentId;

  @override
  State<PaymentCompleteScreen> createState() => _PaymentCompleteScreenState();
}

class _PaymentCompleteScreenState extends State<PaymentCompleteScreen> {
  late final _repository = PaymentRepository(Supabase.instance.client);
  PaymentReceipt? _receipt;
  bool _loading = true;
  String? _error;

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final receipt = await _repository.fetchReceipt(widget.paymentId);
      if (!mounted) return;
      setState(() {
        _receipt = receipt;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Payment receipt load nahi hui: $error';
        _loading = false;
      });
    }
  }

  String _receiptText(PaymentReceipt receipt) => [
    'Sadaqat App — Payment Receipt',
    'Customer: ${receipt.customerName}',
    'Date: ${receipt.date.day}/${receipt.date.month}/${receipt.date.year}',
    'Amount: Rs. ${receipt.amount}',
    'Method: ${receipt.methodLabel}',
    if (receipt.cashCustodian != null)
      'Cash received by: ${receipt.cashCustodian}',
    if (receipt.notes != null && receipt.notes!.isNotEmpty)
      'Notes: ${receipt.notes}',
    if (receipt.currentBalance != null)
      'Current customer balance: Rs. ${receipt.currentBalance}'
    else
      'Current balance unavailable for this archived customer.',
    if (receipt.archived) 'Status: Archived',
    'Receipt reference: ${receipt.id}',
  ].join('\n');

  Future<void> _share() async {
    final receipt = _receipt;
    if (receipt == null) return;
    try {
      await SharePlus.instance.share(
        ShareParams(
          subject: 'Payment receipt for ${receipt.customerName}',
          text: _receiptText(receipt),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      AppNotification.show(
        context,
        'Receipt share nahi hui: $error',
        type: AppNotificationType.error,
      );
    }
  }

  String _money(Decimal? value) => value == null ? 'Unavailable' : 'Rs. $value';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final receipt = _receipt;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Payment Receipt'),
      ),
      body: _loading
          ? SkeletonLoading(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: SkeletonCard(height: 300),
              ),
            )
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    TextButton(onPressed: _load, child: const Text('Retry')),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Icon(
                  Icons.check_circle,
                  color: AppColors.tealBrand,
                  size: 72,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Payment Saved',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        receipt!.customerName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _detail(
                        'Date',
                        '${receipt.date.day}/${receipt.date.month}/${receipt.date.year}',
                      ),
                      _detail('Amount received', 'Rs. ${receipt.amount}'),
                      _detail('Method', receipt.methodLabel),
                      if (receipt.cashCustodian != null)
                        _detail('Cash received by', receipt.cashCustodian!),
                      if (receipt.notes != null && receipt.notes!.isNotEmpty)
                        _detail('Notes', receipt.notes!),
                      const Divider(height: 24),
                      _detail(
                        'Current customer balance',
                        _money(receipt.currentBalance),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'This is the current balance, not a balance snapshot from the payment date.',
                        style: TextStyle(
                          color: AppColors.inkMuted,
                          fontSize: 12,
                        ),
                      ),
                      if (receipt.archived)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text('This payment is archived.'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _share,
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Share Receipt'),
                ),
                OutlinedButton(
                  onPressed: () =>
                      context.go('/customers/${receipt.customerId}'),
                  child: const Text('Open Customer Account'),
                ),
                TextButton(
                  onPressed: () => context.go(
                    '/payments/new?customerId=${receipt.customerId}',
                  ),
                  child: const Text('Record Another Payment'),
                ),
              ],
            ),
    );
  }

  Widget _detail(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: const TextStyle(color: AppColors.inkMuted)),
        ),
        Expanded(flex: 3, child: Text(value, textAlign: TextAlign.end)),
      ],
    ),
  );
}
