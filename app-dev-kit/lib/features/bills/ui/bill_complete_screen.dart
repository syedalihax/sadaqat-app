// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/stitch_header.dart';

class BillCompleteScreen extends StatelessWidget {
  const BillCompleteScreen({
    super.key,
    required this.customerId,
    required this.customerName,
    this.billNumber,
    this.remainingBalance,
    this.period,
  });

  final String customerId;
  final String customerName;
  final String? billNumber;
  final String? remainingBalance;
  final String? period;

  Future<void> _share(BuildContext context) async {
    final text = [
      'Sadaqat Material Suppliers',
      'Bill ${billNumber ?? "HB-NNNN"}',
      'Customer: $customerName',
      if (period != null && period!.isNotEmpty) 'Period: $period',
      if (remainingBalance != null && remainingBalance!.isNotEmpty)
        'Remaining: Rs. $remainingBalance',
    ].join('\n');

    await SharePlus.instance.share(
      ShareParams(text: text, subject: 'Customer Bill'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reference = billNumber ?? 'HB-NNNN';

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              StitchHeader(
                title: 'Digital Bill',
                urduTitle: 'ڈیجیٹل بل',
                onBack: () => context.go('/bills/$customerId'),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 28,
                      ),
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
                          Container(
                            width: 76,
                            height: 76,
                            decoration: const BoxDecoration(
                              color: AppColors.terracottaClay,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 44,
                              color: AppColors.terracotta,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'بل محفوظ اور تیار ہے',
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.ink,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'صداقت میٹریل سپلائرز',
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(
                              color: AppColors.inkMuted,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            reference,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1A1F2329),
                            blurRadius: 16,
                            offset: Offset(0, 8),
                            spreadRadius: -8,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _SummaryRow(label: 'Customer', value: customerName),
                          if (period != null && period!.isNotEmpty)
                            _SummaryRow(label: 'Period', value: period!),
                          _SummaryRow(
                            label: 'Bill Date',
                            value:
                                '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                          ),
                          if (remainingBalance != null)
                            _SummaryRow(
                              label: 'Remaining',
                              value: 'Rs. $remainingBalance',
                              valueColor: AppColors.terracotta,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () => _share(context),
                        icon: const Icon(Icons.share_outlined),
                        label: const Text('بل شیئر کریں'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.navyDeep,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () =>
                          context.go('/customers/$customerId'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('کسٹمر کھاتہ پر واپس جائیں'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.inkMuted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              color: valueColor ?? AppColors.ink,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}
