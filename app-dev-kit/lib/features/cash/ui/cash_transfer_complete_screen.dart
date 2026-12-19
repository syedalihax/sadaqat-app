// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../../../core/widgets/app_notification.dart';
import '../data/cash_repository.dart';

class CashTransferCompleteScreen extends StatefulWidget {
  const CashTransferCompleteScreen({super.key, required this.transferId});

  final String transferId;

  @override
  State<CashTransferCompleteScreen> createState() =>
      _CashTransferCompleteScreenState();
}

class _CashTransferCompleteScreenState
    extends State<CashTransferCompleteScreen> {
  late final _repository = CashRepository(Supabase.instance.client);
  CashTransferRecord? _transfer;
  bool _loading = true;
  String? _error;

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final transfer = await _repository.fetchTransfer(widget.transferId);
      if (!mounted) return;
      setState(() {
        _transfer = transfer;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Cash handover receipt load nahi hui: $error';
        _loading = false;
      });
    }
  }

  String _receiptText(CashTransferRecord transfer) => [
    'Sadaqat App — Cash Handover Receipt',
    'Date: ${transfer.occurredAt.toLocal()}',
    'From: ${transfer.fromAccount}',
    'To: ${transfer.toAccount}',
    'Amount: Rs. ${transfer.amount}',
    if (transfer.notes != null && transfer.notes!.isNotEmpty)
      'Notes: ${transfer.notes}',
    'Reference: ${transfer.id}',
    'Internal cash transfer — not income or expense.',
  ].join('\n');

  Future<void> _share() async {
    final transfer = _transfer;
    if (transfer == null) return;
    try {
      await SharePlus.instance.share(
        ShareParams(
          subject: 'Cash handover receipt',
          text: _receiptText(transfer),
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

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final transfer = _transfer;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Cash Handover Receipt'),
      ),
      body: _loading
          ? SkeletonLoading(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: SkeletonCard(height: 280),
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
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.tealBrand,
                    size: 72,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Rs. ${transfer!.amount}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('From: ${transfer.fromAccount}'),
                        const SizedBox(height: 8),
                        Text('To: ${transfer.toAccount}'),
                        const SizedBox(height: 8),
                        Text('Date: ${transfer.occurredAt.toLocal()}'),
                        if (transfer.notes != null &&
                            transfer.notes!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text('Notes: ${transfer.notes}'),
                        ],
                        const Divider(height: 24),
                        const Text(
                          'Internal cash transfer — not income or expense.',
                          style: TextStyle(
                            color: AppColors.inkMuted,
                            fontSize: 13,
                          ),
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
                ],
              ),
            ),
    );
  }
}
