// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../../../core/widgets/app_notification.dart';

class OperationsScreen extends StatefulWidget {
  const OperationsScreen({super.key, this.initialTabIndex = 0})
    : assert(initialTabIndex >= 0 && initialTabIndex < 3);

  final int initialTabIndex;

  @override
  State<OperationsScreen> createState() => _OperationsScreenState();
}

class _OperationsScreenState extends State<OperationsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _supplier = TextEditingController();
  final _material = TextEditingController();
  final _quantity = TextEditingController();
  final _unit = TextEditingController();
  final _purchaseTotal = TextEditingController();
  final _litres = TextEditingController();
  final _dieselRate = TextEditingController();
  final _dieselTotal = TextEditingController();
  final _expenseAmount = TextEditingController();
  final _notes = TextEditingController();
  List<Map<String, dynamic>> _accounts = const [];
  List<Map<String, dynamic>> _projects = const [];
  String? _cashAccountId;
  String? _projectId;
  String _expenseCategory = 'labour/loading';
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
      length: 3,
      initialIndex: widget.initialTabIndex,
      vsync: this,
    );
    _loadAccounts();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _supplier.dispose();
    _material.dispose();
    _quantity.dispose();
    _unit.dispose();
    _purchaseTotal.dispose();
    _litres.dispose();
    _dieselRate.dispose();
    _dieselTotal.dispose();
    _expenseAmount.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _loadAccounts() async {
    try {
      final client = Supabase.instance.client;
      final results = await Future.wait([
        client
            .from('cash_accounts')
            .select('id,name')
            .eq('is_active', true)
            .order('name'),
        client
            .from('projects')
            .select('id,name')
            .eq('is_active', true)
            .isFilter('deleted_at', null)
            .order('name'),
      ]);
      if (!mounted) return;
      setState(() {
        _accounts = [
          for (final row in results[0] as List)
            Map<String, dynamic>.from(row as Map),
        ];
        _projects = [
          for (final row in results[1] as List)
            Map<String, dynamic>.from(row as Map),
        ];
        _cashAccountId = _accounts.isEmpty
            ? null
            : _accounts.first['id'].toString();
        _loading = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError = 'Options load nahi huay: $error';
        });
      }
    }
  }

  Future<void> _savePurchase() async {
    final total = num.tryParse(_purchaseTotal.text.trim());
    if (total == null || total <= 0) {
      _showMessage(
        'Enter a valid purchase total.',
        type: AppNotificationType.warning,
      );
      return;
    }
    await _save('record_purchase', {
      'p_id': const Uuid().v4(),
      'p_date': DateTime.now().toIso8601String().substring(0, 10),
      'p_supplier': _supplier.text.trim(),
      'p_material': _material.text.trim(),
      'p_quantity': num.tryParse(_quantity.text.trim()),
      'p_unit': _unit.text.trim(),
      'p_total': total,
      'p_method': 'cash',
      'p_cash_account_id': _cashAccountId,
      'p_notes': _notes.text.trim(),
    }, 'Purchase saved.');
  }

  Future<void> _saveDiesel() async {
    final litres = num.tryParse(_litres.text.trim());
    final rate = num.tryParse(_dieselRate.text.trim());
    final total = num.tryParse(_dieselTotal.text.trim());
    if (litres == null ||
        litres <= 0 ||
        rate == null ||
        rate <= 0 ||
        total == null ||
        total <= 0) {
      _showMessage(
        'Enter valid litres, rate, and total.',
        type: AppNotificationType.warning,
      );
      return;
    }
    await _save('record_diesel', {
      'p_id': const Uuid().v4(),
      'p_date': DateTime.now().toIso8601String().substring(0, 10),
      'p_litres': litres,
      'p_rate': rate,
      'p_total': total,
      'p_pump': null,
      'p_cash_account_id': _cashAccountId,
      'p_saving': 0,
      'p_notes': _notes.text.trim(),
    }, 'Diesel purchase saved.');
  }

  Future<void> _saveExpense() async {
    final amount = num.tryParse(_expenseAmount.text.trim());
    if (amount == null || amount <= 0) {
      _showMessage(
        'Enter a valid expense amount.',
        type: AppNotificationType.warning,
      );
      return;
    }
    final params = {
      'p_id': const Uuid().v4(),
      'p_date': DateTime.now().toIso8601String().substring(0, 10),
      'p_category': _expenseCategory,
      'p_amount': amount,
      'p_cash_account_id': _cashAccountId,
      'p_notes': _notes.text.trim(),
    };
    if (_projectId == null) {
      await _save('record_expense', params, 'Expense saved.');
    } else {
      await _save('record_project_expense', {
        ...params,
        'p_project_id': _projectId,
      }, 'Project expense saved.');
    }
  }

  Future<void> _save(
    String function,
    Map<String, dynamic> params,
    String successMessage,
  ) async {
    try {
      await Supabase.instance.client.rpc(function, params: params);
      if (mounted) {
        _showMessage(successMessage, type: AppNotificationType.success);
      }
    } catch (error) {
      if (mounted) {
        _showMessage('Save nahi hua: $error', type: AppNotificationType.error);
      }
    }
  }

  void _showMessage(
    String message, {
    AppNotificationType type = AppNotificationType.info,
  }) {
    AppNotification.show(context, message, type: type);
  }

  Widget _cashAccountField() => DropdownButtonFormField<String>(
    initialValue: _cashAccountId,
    decoration: const InputDecoration(
      labelText: 'Cash custodian',
      filled: true,
      fillColor: AppColors.surfaceCard,
    ),
    items: [
      for (final account in _accounts)
        DropdownMenuItem(
          value: account['id'].toString(),
          child: Text(account['name'].toString()),
        ),
    ],
    onChanged: (value) => setState(() => _cashAccountId = value),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text('Purchases / Diesel / Expenses'),
        actions: [
          IconButton(
            tooltip: 'Operations history',
            onPressed: () => context.push('/operations/history'),
            icon: const Icon(Icons.history),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Purchases'),
            Tab(text: 'Diesel'),
            Tab(text: 'Expenses'),
          ],
        ),
      ),
      body: _loading
          ? SkeletonLoading(
              child: ListView(
                padding: EdgeInsets.all(16),
                physics: NeverScrollableScrollPhysics(),
                children: [
                  SkeletonCard(height: 100, radius: 16),
                  SizedBox(height: 12),
                  SkeletonGrid(columns: 2, itemCount: 4),
                  SizedBox(height: 12),
                  SkeletonCard(height: 140, radius: 16),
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
                      _loadAccounts();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : TabBarView(
              controller: _tabs,
              children: [
                _simpleForm([
                  TextField(
                    controller: _supplier,
                    decoration: const InputDecoration(labelText: 'Supplier'),
                  ),
                  TextField(
                    controller: _material,
                    decoration: const InputDecoration(labelText: 'Material'),
                  ),
                  TextField(
                    controller: _quantity,
                    decoration: const InputDecoration(labelText: 'Quantity'),
                  ),
                  TextField(
                    controller: _unit,
                    decoration: const InputDecoration(labelText: 'Unit'),
                  ),
                  TextField(
                    controller: _purchaseTotal,
                    decoration: const InputDecoration(labelText: 'Total'),
                  ),
                  _cashAccountField(),
                  TextField(
                    controller: _notes,
                    decoration: const InputDecoration(labelText: 'Notes'),
                  ),
                  ElevatedButton(
                    onPressed: _savePurchase,
                    child: const Text('Save Purchase'),
                  ),
                ]),
                _simpleForm([
                  TextField(
                    controller: _litres,
                    decoration: const InputDecoration(labelText: 'Litres'),
                  ),
                  TextField(
                    controller: _dieselRate,
                    decoration: const InputDecoration(labelText: 'Rate/litre'),
                  ),
                  TextField(
                    controller: _dieselTotal,
                    decoration: const InputDecoration(labelText: 'Total'),
                  ),
                  _cashAccountField(),
                  TextField(
                    controller: _notes,
                    decoration: const InputDecoration(labelText: 'Notes'),
                  ),
                  ElevatedButton(
                    onPressed: _saveDiesel,
                    child: const Text('Save Diesel'),
                  ),
                ]),
                _simpleForm([
                  DropdownButtonFormField<String>(
                    initialValue: _expenseCategory,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: const [
                      DropdownMenuItem(
                        value: 'labour/loading',
                        child: Text('Labour/loading'),
                      ),
                      DropdownMenuItem(
                        value: 'repairs/maintenance',
                        child: Text('Repairs/maintenance'),
                      ),
                      DropdownMenuItem(
                        value: 'tyres/parts',
                        child: Text('Tyres/parts'),
                      ),
                      DropdownMenuItem(
                        value: 'general',
                        child: Text('General'),
                      ),
                    ],
                    onChanged: (value) => setState(
                      () => _expenseCategory = value ?? 'labour/loading',
                    ),
                  ),
                  TextField(
                    controller: _expenseAmount,
                    decoration: const InputDecoration(labelText: 'Amount'),
                  ),
                  if (_projects.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: _projectId ?? '',
                      decoration: const InputDecoration(
                        labelText: 'Project (optional)',
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: '',
                          child: Text('Not linked to a project'),
                        ),
                        for (final project in _projects)
                          DropdownMenuItem(
                            value: project['id'].toString(),
                            child: Text(project['name'].toString()),
                          ),
                      ],
                      onChanged: (value) => setState(
                        () => _projectId = value == null || value.isEmpty
                            ? null
                            : value,
                      ),
                    ),
                  _cashAccountField(),
                  TextField(
                    controller: _notes,
                    decoration: const InputDecoration(labelText: 'Notes'),
                  ),
                  ElevatedButton(
                    onPressed: _saveExpense,
                    child: const Text('Save Expense'),
                  ),
                ]),
              ],
            ),
    );
  }

  Widget _simpleForm(List<Widget> children) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final child in children) ...[
              child,
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    ],
  );
}
