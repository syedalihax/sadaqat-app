import 'dart:async';
import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show
        AuthException,
        AuthRetryableFetchException,
        PostgrestException,
        Supabase;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../../../core/widgets/app_notification.dart';

String normalizeBrickMark(String value) => value.trim().toUpperCase();

class YardSettingsScreen extends StatefulWidget {
  const YardSettingsScreen({super.key});

  @override
  State<YardSettingsScreen> createState() => _YardSettingsScreenState();
}

class _YardSettingsScreenState extends State<YardSettingsScreen> {
  final _markController = TextEditingController();
  final _client = Supabase.instance.client;
  List<Map<String, dynamic>> _vehicles = const [];
  List<Map<String, dynamic>> _marks = const [];
  final Set<String> _savingVehicleIds = {};
  final Set<String> _savingMarkIds = {};
  bool _loading = true;
  bool _savingMark = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _markController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await Future.wait<List<Map<String, dynamic>>>([
        _fetchVehicles(),
        _fetchBrickMarks(),
      ]);
      if (!mounted) return;
      setState(() {
        _vehicles = result[0];
        _marks = result[1];
        _loading = false;
      });
    } on AuthRetryableFetchException catch (error) {
      _loadError('Connection failed: $error');
    } on SocketException catch (error) {
      _loadError('Connection failed: $error');
    } on TimeoutException catch (error) {
      _loadError('Settings request timed out: $error');
    } on AuthException catch (error) {
      _loadError('Authentication error: $error');
    } on PostgrestException catch (error) {
      _loadError('Database settings query failed: ${error.message}');
    }
  }

  Future<List<Map<String, dynamic>>> _fetchVehicles() async {
    final rows = await _client
        .from('vehicles')
        .select('id,name,type,driver_name,is_active')
        .order('type')
        .order('name');
    return [for (final row in rows) Map<String, dynamic>.from(row)];
  }

  Future<List<Map<String, dynamic>>> _fetchBrickMarks() async {
    final rows = await _client
        .from('brick_marks')
        .select('id,name,is_active')
        .order('name');
    return [for (final row in rows) Map<String, dynamic>.from(row)];
  }

  void _loadError(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _loading = false;
    });
  }

  Future<void> _setVehicleActive(String id, bool isActive) async {
    setState(() => _savingVehicleIds.add(id));
    try {
      await _client
          .from('vehicles')
          .update({'is_active': isActive})
          .eq('id', id);
      if (!mounted) return;
      setState(() {
        _vehicles = [
          for (final vehicle in _vehicles)
            if (vehicle['id'].toString() == id)
              {...vehicle, 'is_active': isActive}
            else
              vehicle,
        ];
      });
    } on AuthRetryableFetchException catch (error) {
      _showMessage('Connection failed while saving vehicle: $error');
    } on SocketException catch (error) {
      _showMessage('Connection failed while saving vehicle: $error');
    } on TimeoutException catch (error) {
      _showMessage('Saving vehicle settings timed out: $error');
    } on AuthException catch (error) {
      _showMessage('Authentication error: $error');
    } on PostgrestException catch (error) {
      _showMessage('Vehicle setting could not be saved: ${error.message}');
    } finally {
      if (mounted) setState(() => _savingVehicleIds.remove(id));
    }
  }

  Future<void> _setMarkActive(String id, bool isActive) async {
    setState(() => _savingMarkIds.add(id));
    try {
      await _client
          .from('brick_marks')
          .update({'is_active': isActive})
          .eq('id', id);
      if (!mounted) return;
      setState(() {
        _marks = [
          for (final mark in _marks)
            if (mark['id'].toString() == id)
              {...mark, 'is_active': isActive}
            else
              mark,
        ];
      });
    } on AuthRetryableFetchException catch (error) {
      _showMessage('Connection failed while saving brick mark: $error');
    } on SocketException catch (error) {
      _showMessage('Connection failed while saving brick mark: $error');
    } on TimeoutException catch (error) {
      _showMessage('Saving brick mark settings timed out: $error');
    } on AuthException catch (error) {
      _showMessage('Authentication error: $error');
    } on PostgrestException catch (error) {
      _showMessage('Brick mark setting could not be saved: ${error.message}');
    } finally {
      if (mounted) setState(() => _savingMarkIds.remove(id));
    }
  }

  Future<void> _addMark() async {
    final name = normalizeBrickMark(_markController.text);
    if (name.isEmpty) {
      _showMessage(
        'Enter a brick mark first.',
        type: AppNotificationType.warning,
      );
      return;
    }
    setState(() => _savingMark = true);
    try {
      final existing = await _client
          .from('brick_marks')
          .select('id,is_active')
          .eq('name', name)
          .maybeSingle();
      if (existing != null) {
        final id = existing['id'].toString();
        if (existing['is_active'] != true) {
          await _client
              .from('brick_marks')
              .update({'is_active': true})
              .eq('id', id);
          await _load();
          _markController.clear();
          _showMessage(
            'Existing mark reactivated.',
            type: AppNotificationType.success,
          );
        } else {
          _showMessage(
            'This mark is already active.',
            type: AppNotificationType.warning,
          );
        }
        return;
      }

      await _client.from('brick_marks').insert({'name': name});
      _markController.clear();
      await _load();
      _showMessage('Brick mark added.', type: AppNotificationType.success);
    } on AuthRetryableFetchException catch (error) {
      _showMessage('Connection failed while saving brick mark: $error');
    } on SocketException catch (error) {
      _showMessage('Connection failed while saving brick mark: $error');
    } on TimeoutException catch (error) {
      _showMessage('Saving brick mark timed out: $error');
    } on AuthException catch (error) {
      _showMessage('Authentication error: $error');
    } on PostgrestException catch (error) {
      _showMessage('Brick mark could not be saved: ${error.message}');
    } finally {
      if (mounted) setState(() => _savingMark = false);
    }
  }

  void _showMessage(
    String message, {
    AppNotificationType type = AppNotificationType.error,
  }) {
    if (!mounted) return;
    AppNotification.show(context, message, type: type);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.surface,
    appBar: AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      title: const Text('Yard settings'),
      actions: [
        IconButton(
          tooltip: 'Refresh',
          onPressed: _loading ? null : _load,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: _loading
        ? SkeletonLoading(
            child: ListView(
              padding: EdgeInsets.all(16),
              physics: NeverScrollableScrollPhysics(),
              children: [
                SkeletonCard(height: 120, radius: 16),
                SizedBox(height: 16),
                SkeletonGrid(columns: 3, itemCount: 6),
                SizedBox(height: 16),
                SkeletonCard(height: 140, radius: 16),
              ],
            ),
          )
        : _error != null
        ? _errorView()
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _vehiclesSection(),
              const SizedBox(height: 16),
              _marksSection(),
              const SizedBox(height: 16),
              const Text(
                'Cash accounts and user access are not editable here.',
                style: TextStyle(color: AppColors.inkMuted),
              ),
            ],
          ),
  );

  Widget _errorView() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Yard settings could not be loaded.'),
          const SizedBox(height: 8),
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _load, child: const Text('Retry')),
        ],
      ),
    ),
  );

  Widget _vehiclesSection() => _section(
    title: 'Vehicles and drivers',
    children: [
      for (final vehicle in _vehicles)
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          secondary: Icon(
            vehicle['type'] == 'dumper'
                ? Icons.local_shipping_outlined
                : Icons.agriculture_outlined,
          ),
          title: Text(vehicle['name'].toString()),
          subtitle: Text(
            [
              vehicle['type'].toString(),
              if ((vehicle['driver_name']?.toString() ?? '').isNotEmpty)
                'Driver: ${vehicle['driver_name']}',
            ].join(' · '),
          ),
          value: vehicle['is_active'] == true,
          onChanged: _savingVehicleIds.contains(vehicle['id'].toString())
              ? null
              : (value) => _setVehicleActive(vehicle['id'].toString(), value),
        ),
    ],
  );

  Widget _marksSection() => _section(
    title: 'Brick marks',
    children: [
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final mark in _marks)
            FilterChip(
              label: Text(mark['name'].toString()),
              selected: mark['is_active'] == true,
              onSelected: _savingMarkIds.contains(mark['id'].toString())
                  ? null
                  : (value) => _setMarkActive(mark['id'].toString(), value),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _markController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'New brick mark',
                hintText: 'e.g. 786',
                filled: true,
                fillColor: AppColors.surface,
              ),
              onSubmitted: (_) => _addMark(),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: _savingMark ? null : _addMark,
            child: _savingMark
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Add'),
          ),
        ],
      ),
    ],
  );

  Widget _section({required String title, required List<Widget> children}) =>
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      );
}
