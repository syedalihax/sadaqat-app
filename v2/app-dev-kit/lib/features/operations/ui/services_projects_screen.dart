// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/theme/app_colors.dart';

class ServicesProjectsScreen extends StatefulWidget {
  const ServicesProjectsScreen({super.key});

  @override
  State<ServicesProjectsScreen> createState() => _ServicesProjectsScreenState();
}

class _ServicesProjectsScreenState extends State<ServicesProjectsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  final _category = TextEditingController();
  final _total = TextEditingController();
  final _projectName = TextEditingController();

  @override
  void dispose() {
    _tabs.dispose();
    _category.dispose();
    _total.dispose();
    _projectName.dispose();
    super.dispose();
  }

  Future<void> _saveService() async {
    final total = num.tryParse(_total.text.trim());
    if (total == null) return;
    await Supabase.instance.client.from('services').insert({
      'id': const Uuid().v4(),
      'category': _category.text.trim(),
      'total': total,
      'service_date': DateTime.now().toIso8601String().substring(0, 10),
    });
  }

  Future<void> _saveProject() async {
    if (_projectName.text.trim().isEmpty) return;
    await Supabase.instance.client.from('projects').insert({
      'id': const Uuid().v4(),
      'name': _projectName.text.trim(),
      'start_date': DateTime.now().toIso8601String().substring(0, 10),
    });
  }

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
      body: TabBarView(
        controller: _tabs,
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _category,
                decoration: const InputDecoration(
                  labelText: 'Service category',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _total,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Total'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _saveService,
                child: const Text('Save Service'),
              ),
            ],
          ),
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _projectName,
                decoration: const InputDecoration(labelText: 'Project name'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _saveProject,
                child: const Text('Save Project'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
