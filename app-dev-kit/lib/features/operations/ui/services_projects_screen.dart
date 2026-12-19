// ignore: deprecated_member_use
import 'package:decimal/decimal.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../../../core/utils/business_dates.dart';
import '../../../../core/widgets/app_notification.dart';

const _serviceCategories = [
  'Kachra pickup',
  'Transport',
  'Demolition/excavation',
  'Land leveling',
  'Loading other vehicles',
  'Yard loading',
];

class ServicesProjectsScreen extends StatefulWidget {
  const ServicesProjectsScreen({super.key, this.initialTabIndex = 0})
    : assert(initialTabIndex >= 0 && initialTabIndex < 2);

  final int initialTabIndex;

  @override
  State<ServicesProjectsScreen> createState() => _ServicesProjectsScreenState();
}

class _ServicesProjectsScreenState extends State<ServicesProjectsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: 2,
    initialIndex: widget.initialTabIndex,
    vsync: this,
  );
  final _total = TextEditingController();
  final _notes = TextEditingController();
  final _projectName = TextEditingController();
  final _projectNotes = TextEditingController();
  late DateTime _serviceDate = businessToday;
  late DateTime _projectStartDate = businessToday;
  String _category = _serviceCategories.first;
  String? _customerId;
  String? _vehicleId;
  String? _serviceProjectId;
  List<Map<String, dynamic>> _customers = const [];
  List<Map<String, dynamic>> _vehicles = const [];
  List<Map<String, dynamic>> _projects = const [];
  Map<String, Map<String, dynamic>> _projectSummaries = const {};
  List<Map<String, dynamic>> _services = const [];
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
    _tabs.dispose();
    _total.dispose();
    _notes.dispose();
    _projectName.dispose();
    _projectNotes.dispose();
    super.dispose();
  }

  String _dateString(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final client = Supabase.instance.client;
      final results = await Future.wait<dynamic>([
        client
            .from('customer_balances')
            .select('customer_id,name')
            .eq('is_active', true)
            .order('name')
            .then<dynamic>((rows) => rows),
        client
            .from('vehicles')
            .select('id,name')
            .eq('is_active', true)
            .order('name')
            .then<dynamic>((rows) => rows),
        client
            .from('projects')
            .select('id,name,start_date,notes,is_active')
            .isFilter('deleted_at', null)
            .order('name')
            .then<dynamic>((rows) => rows),
        client
            .from('services')
            .select(
              'id,service_date,category,total,notes,customers(name),vehicles(name),projects(name)',
            )
            .isFilter('deleted_at', null)
            .order('service_date', ascending: false)
            .limit(100)
            .then<dynamic>((rows) => rows),
        client.rpc('project_summaries').then<dynamic>((rows) => rows),
      ]);
      if (!mounted) return;
      setState(() {
        _customers = _maps(results[0]);
        _vehicles = _maps(results[1]);
        _projects = _maps(results[2]);
        _services = _maps(results[3]);
        _projectSummaries = {
          for (final summary in _maps(results[4]))
            summary['project_id'].toString(): summary,
        };
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'Services / projects load nahi huay: $error';
      });
    }
  }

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

  Future<void> _pickDate({required bool project}) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: project ? _projectStartDate : _serviceDate,
      firstDate: earliestBusinessDate,
      lastDate: businessDatePickerLastDate(
        futureWindow: const Duration(days: 365),
      ),
    );
    if (selected == null) return;
    setState(() {
      if (project) {
        _projectStartDate = selected;
      } else {
        _serviceDate = selected;
      }
    });
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

  Future<void> _saveService() async {
    final total = Decimal.tryParse(_total.text.trim());
    if (total == null || total.compareTo(Decimal.zero) < 0) {
      AppNotification.show(
        context,
        'Enter a valid service total.',
        type: AppNotificationType.warning,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await Supabase.instance.client.from('services').insert({
        'id': const Uuid().v4(),
        'category': _category,
        'service_date': _dateString(_serviceDate),
        'customer_id': _customerId,
        'vehicle_id': _vehicleId,
        'project_id': _serviceProjectId,
        'total': total.toString(),
        'notes': _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      });
      _total.clear();
      _notes.clear();
      if (!mounted) return;
      AppNotification.show(
        context,
        'Service saved.',
        type: AppNotificationType.success,
      );
      await _load();
    } catch (error) {
      if (!mounted) return;
      AppNotification.show(
        context,
        'Service save nahi hui: $error',
        type: AppNotificationType.error,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveProject() async {
    final name = _projectName.text.trim();
    if (name.isEmpty) {
      AppNotification.show(
        context,
        'Project name required.',
        type: AppNotificationType.warning,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await Supabase.instance.client.from('projects').insert({
        'id': const Uuid().v4(),
        'name': name,
        'start_date': _dateString(_projectStartDate),
        'notes': _projectNotes.text.trim().isEmpty
            ? null
            : _projectNotes.text.trim(),
      });
      _projectName.clear();
      _projectNotes.clear();
      if (!mounted) return;
      AppNotification.show(
        context,
        'Project saved.',
        type: AppNotificationType.success,
      );
      await _load();
    } catch (error) {
      if (!mounted) return;
      AppNotification.show(
        context,
        'Project save nahi hua: $error',
        type: AppNotificationType.error,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _optionalSelect({
    required String label,
    required String? selectedId,
    required List<Map<String, dynamic>> rows,
    required String idKey,
    required ValueChanged<String?> onChanged,
  }) => DropdownButtonFormField<String>(
    initialValue: selectedId ?? '',
    decoration: InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.surfaceCard,
    ),
    items: [
      const DropdownMenuItem(value: '', child: Text('None')),
      for (final row in rows)
        DropdownMenuItem(
          value: row[idKey].toString(),
          child: Text(row['name'].toString()),
        ),
    ],
    onChanged: (value) =>
        onChanged(value == null || value.isEmpty ? null : value),
  );

  Widget _serviceForm() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OutlinedButton.icon(
              onPressed: () => _pickDate(project: false),
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(_formatDate(_serviceDate)),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Service type'),
              items: [
                for (final category in _serviceCategories)
                  DropdownMenuItem(value: category, child: Text(category)),
              ],
              onChanged: (value) =>
                  setState(() => _category = value ?? _serviceCategories.first),
            ),
            const SizedBox(height: 12),
            _optionalSelect(
              label: 'Customer (optional)',
              selectedId: _customerId,
              rows: _customers,
              idKey: 'customer_id',
              onChanged: (value) => setState(() => _customerId = value),
            ),
            const SizedBox(height: 12),
            _optionalSelect(
              label: 'Vehicle (optional)',
              selectedId: _vehicleId,
              rows: _vehicles,
              idKey: 'id',
              onChanged: (value) => setState(() => _vehicleId = value),
            ),
            const SizedBox(height: 12),
            _optionalSelect(
              label: 'Project (optional)',
              selectedId: _serviceProjectId,
              rows: _projects
                  .where((project) => project['is_active'] == true)
                  .toList(),
              idKey: 'id',
              onChanged: (value) => setState(() => _serviceProjectId = value),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _total,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Recorded service total',
                prefixText: 'Rs. ',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notes,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
              maxLines: 2,
            ),
            const SizedBox(height: 8),
            const Text(
              'This records a service amount; it does not record a cash receipt.',
              style: TextStyle(color: AppColors.inkMuted, fontSize: 12),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _saving ? null : _saveService,
              child: _saving
                  ? const CircularProgressIndicator()
                  : const Text('Save Service'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Text('Recent Services', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      if (_services.isEmpty)
        const Padding(
          padding: EdgeInsets.all(12),
          child: Text('No services recorded yet.'),
        ),
      for (final service in _services)
        Card(
          color: AppColors.surfaceCard,
          child: ListTile(
            title: Text(service['category']?.toString() ?? 'Service'),
            subtitle: Text(
              [
                service['service_date']?.toString() ?? '',
                _relation(service['customers']),
                _relation(service['vehicles']),
                _relation(service['projects']),
              ].where((value) => value.isNotEmpty).join(' · '),
            ),
            trailing: Text('Rs. ${service['total']}'),
          ),
        ),
    ],
  );

  Widget _projectForm() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _projectName,
              decoration: const InputDecoration(labelText: 'Project name'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _pickDate(project: true),
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('Start: ${_formatDate(_projectStartDate)}'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _projectNotes,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _saving ? null : _saveProject,
              child: _saving
                  ? const CircularProgressIndicator()
                  : const Text('Save Project'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      if (_projects.isEmpty)
        const Padding(
          padding: EdgeInsets.all(12),
          child: Text('No projects recorded yet.'),
        ),
      for (final project in _projects)
        Builder(
          builder: (context) {
            final id = project['id'].toString();
            final net = _projectSummaries[id]?['recorded_net']?.toString();
            return Card(
              color: AppColors.surfaceCard,
              child: ListTile(
                title: Text(project['name'].toString()),
                subtitle: Text(
                  'Recorded net: ${net == null ? 'Unavailable' : 'Rs. $net'}'
                  '${project['is_active'] == true ? '' : ' · Inactive'}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/projects/$id'),
              ),
            );
          },
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text('Services / Projects'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Services'),
            Tab(text: 'Projects'),
          ],
        ),
      ),
      body: _loading
          ? SkeletonLoading(
              child: ListView(
                padding: EdgeInsets.all(16),
                physics: NeverScrollableScrollPhysics(),
                children: [
                  SkeletonCard(height: 140, radius: 16),
                  SizedBox(height: 12),
                  SkeletonGrid(columns: 2, itemCount: 4),
                  SizedBox(height: 12),
                  SkeletonList(itemCount: 4),
                ],
              ),
            )
          : _loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_loadError!, textAlign: TextAlign.center),
                    TextButton(onPressed: _load, child: const Text('Retry')),
                  ],
                ),
              ),
            )
          : TabBarView(
              controller: _tabs,
              children: [_serviceForm(), _projectForm()],
            ),
    );
  }
}
