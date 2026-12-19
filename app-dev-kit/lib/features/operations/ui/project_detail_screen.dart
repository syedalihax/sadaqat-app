// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/skeleton_loading.dart';

class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final String projectId;

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  Map<String, dynamic>? _project;
  Map<String, dynamic>? _summary;
  List<Map<String, dynamic>> _deliveries = const [];
  List<Map<String, dynamic>> _services = const [];
  List<Map<String, dynamic>> _expenses = const [];
  bool _loading = true;
  String? _error;

  List<Map<String, dynamic>> _maps(dynamic rows) => [
    for (final row in rows as List) Map<String, dynamic>.from(row as Map),
  ];

  String _relation(dynamic value) {
    if (value is Map) return value['name']?.toString() ?? '';
    if (value is List && value.isNotEmpty && value.first is Map) {
      return (value.first as Map)['name']?.toString() ?? '';
    }
    return '';
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final client = Supabase.instance.client;
      final results = await Future.wait([
        client
            .from('projects')
            .select('id,name,start_date,notes,is_active')
            .eq('id', widget.projectId)
            .isFilter('deleted_at', null)
            .maybeSingle(),
        client
            .from('deliveries')
            .select('id,delivery_date,total,loads,customers(name),items(name)')
            .eq('project_id', widget.projectId)
            .isFilter('deleted_at', null)
            .order('delivery_date', ascending: false),
        client
            .from('services')
            .select('id,service_date,category,total,notes,customers(name)')
            .eq('project_id', widget.projectId)
            .isFilter('deleted_at', null)
            .order('service_date', ascending: false),
        client
            .from('expenses')
            .select('id,expense_date,category,amount,notes,cash_accounts(name)')
            .eq('project_id', widget.projectId)
            .isFilter('deleted_at', null)
            .order('expense_date', ascending: false),
        client.rpc('project_summaries'),
      ]);
      final projectRow = results[0] as Map<String, dynamic>?;
      if (projectRow == null) throw StateError('Project not found.');
      final summaries = _maps(results[4]);
      final summary = summaries.where(
        (row) => row['project_id'].toString() == widget.projectId,
      );
      if (!mounted) return;
      setState(() {
        _project = projectRow;
        _summary = summary.isEmpty ? null : summary.first;
        _deliveries = _maps(results[1]);
        _services = _maps(results[2]);
        _expenses = _maps(results[3]);
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Project load nahi hua: $error';
        _loading = false;
      });
    }
  }

  Widget _amountRow(String label, dynamic amount) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(label)),
        Text(
          amount == null ? 'Unavailable' : 'Rs. $amount',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );

  Widget _section(
    String title,
    List<Map<String, dynamic>> rows,
    String dateKey,
    String valueKey,
    String Function(Map<String, dynamic>) detail,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 18),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (rows.isEmpty)
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text('No linked records.'),
          ),
        for (final row in rows)
          Card(
            color: AppColors.surfaceCard,
            child: ListTile(
              title: Text(detail(row)),
              subtitle: Text(row[dateKey]?.toString() ?? ''),
              trailing: Text('Rs. ${row[valueKey]}'),
            ),
          ),
      ],
    );
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(_project?['name']?.toString() ?? 'Project'),
      ),
      body: _loading
          ? SkeletonLoading(
              child: ListView(
                padding: EdgeInsets.all(16),
                physics: NeverScrollableScrollPhysics(),
                children: [
                  SkeletonCard(height: 170),
                  SizedBox(height: 16),
                  SkeletonGrid(columns: 3, itemCount: 3),
                  SizedBox(height: 16),
                  SkeletonList(itemCount: 5),
                ],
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
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _project?['start_date']?.toString() ??
                            'Start date not set',
                      ),
                      if ((_project?['notes']?.toString() ?? '').isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(_project!['notes'].toString()),
                        ),
                      const Divider(height: 24),
                      _amountRow(
                        'Delivery billed',
                        _summary?['delivery_income'],
                      ),
                      _amountRow(
                        'Service recorded',
                        _summary?['service_income'],
                      ),
                      _amountRow(
                        'Direct project expenses',
                        _summary?['direct_expenses'],
                      ),
                      const Divider(height: 20),
                      _amountRow('Recorded net', _summary?['recorded_net']),
                      const SizedBox(height: 6),
                      const Text(
                        'Recorded/billed amounts are not cash collected. Recorded net is not cash profit.',
                        style: TextStyle(
                          color: AppColors.inkMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                _section(
                  'Linked Deliveries',
                  _deliveries,
                  'delivery_date',
                  'total',
                  (row) => [
                    _relation(row['items']),
                    _relation(row['customers']),
                    '${row['loads'] ?? 0} load(s)',
                  ].where((value) => value.isNotEmpty).join(' · '),
                ),
                _section(
                  'Linked Services',
                  _services,
                  'service_date',
                  'total',
                  (row) => [
                    row['category']?.toString() ?? 'Service',
                    _relation(row['customers']),
                    row['notes']?.toString() ?? '',
                  ].where((value) => value.isNotEmpty).join(' · '),
                ),
                _section(
                  'Direct Expenses',
                  _expenses,
                  'expense_date',
                  'amount',
                  (row) => [
                    row['category']?.toString() ?? 'Expense',
                    _relation(row['cash_accounts']),
                    row['notes']?.toString() ?? '',
                  ].where((value) => value.isNotEmpty).join(' · '),
                ),
              ],
            ),
    );
  }
}
