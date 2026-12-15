// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_colors.dart';

class OperationsScreen extends StatefulWidget {
  const OperationsScreen({super.key});

  @override
  State<OperationsScreen> createState() => _OperationsScreenState();
}

class _OperationsScreenState extends State<OperationsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);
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
  String? _cashAccountId;
  String _expenseCategory = 'labour/loading';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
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
      final rows = await Supabase.instance.client
          .from('cash_accounts')
          .select('id,name');
      if (!mounted) return;
      setState(() {
        _accounts = [
          for (final row in rows) Map<String, dynamic>.from(row as Map),
        ];
        _cashAccountId = _accounts.isEmpty
            ? null
            : _accounts.first['id'].toString();
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _savePurchase() async {
    final total = num.tryParse(_purchaseTotal.text.trim());
    if (total == null || total <= 0) return;
    await Supabase.instance.client.rpc(
      'record_purchase',
      params: {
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
      },
    );
  }

  Future<void> _saveDiesel() async {
    final litres = num.tryParse(_litres.text.trim());
    final rate = num.tryParse(_dieselRate.text.trim());
    final total = num.tryParse(_dieselTotal.text.trim());
    if (litres == null || rate == null || total == null) return;
    await Supabase.instance.client.rpc(
      'record_diesel',
      params: {
        'p_id': const Uuid().v4(),
        'p_date': DateTime.now().toIso8601String().substring(0, 10),
        'p_litres': litres,
        'p_rate': rate,
        'p_total': total,
        'p_pump': null,
        'p_cash_account_id': _cashAccountId,
        'p_saving': 0,
        'p_notes': _notes.text.trim(),
      },
    );
  }

  Future<void> _saveExpense() async {
    final amount = num.tryParse(_expenseAmount.text.trim());
    if (amount == null || amount <= 0) return;
    await Supabase.instance.client.rpc(
      'record_expense',
      params: {
        'p_id': const Uuid().v4(),
        'p_date': DateTime.now().toIso8601String().substring(0, 10),
        'p_category': _expenseCategory,
        'p_amount': amount,
        'p_cash_account_id': _cashAccountId,
        'p_notes': _notes.text.trim(),
      },
    );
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
          ? const Center(child: CircularProgressIndicator())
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
