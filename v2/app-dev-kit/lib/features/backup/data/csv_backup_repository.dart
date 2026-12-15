import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'csv_backup_file.dart';

class CsvBackupRepository {
  const CsvBackupRepository(this._client);

  static const _pageSize = 500;
  final SupabaseClient _client;

  Future<List<CsvBackupFile>> exportAll() async {
    final timestamp = DateFormat('yyyyMMdd-HHmmss').format(DateTime.now());
    final files = <CsvBackupFile>[];
    for (final table in _backupTables) {
      final rows = await _fetchAllRows(table);
      files.add(
        CsvBackupFile(
          name: 'sadaqat-backup-$timestamp-${table.fileStem}.csv',
          bytes: encodeCsvRows(table.columns, rows),
        ),
      );
    }
    return files;
  }

  Future<List<Map<String, dynamic>>> _fetchAllRows(_BackupTable table) async {
    final rows = <Map<String, dynamic>>[];
    var offset = 0;
    while (true) {
      final page = await _client
          .from(table.tableName)
          .select(table.columns.join(','))
          .order('id')
          .range(offset, offset + _pageSize - 1);
      rows.addAll(page.map((row) => Map<String, dynamic>.from(row)));
      if (page.length < _pageSize) return rows;
      offset += page.length;
    }
  }
}

class _BackupTable {
  const _BackupTable(this.fileStem, this.tableName, this.columns);

  final String fileStem;
  final String tableName;
  final List<String> columns;
}

const _backupTables = [
  _BackupTable('profiles', 'profiles', [
    'id',
    'full_name',
    'role',
    'created_at',
  ]),
  _BackupTable('customers', 'customers', [
    'id',
    'name',
    'phone',
    'address',
    'notes',
    'is_active',
    'created_by',
    'created_at',
    'updated_at',
    'deleted_at',
    'deleted_by',
  ]),
  _BackupTable('vehicles', 'vehicles', [
    'id',
    'name',
    'type',
    'driver_name',
    'is_active',
    'created_at',
  ]),
  _BackupTable('items', 'items', [
    'id',
    'name',
    'default_unit',
    'default_rate',
    'is_active',
    'created_at',
    'kind',
  ]),
  _BackupTable('item-prices', 'item_prices', [
    'id',
    'item_id',
    'unit',
    'rate',
    'redi_per_unit',
    'asks_quantity',
    'sort_order',
    'is_active',
    'created_at',
    'updated_at',
  ]),
  _BackupTable('brick-marks', 'brick_marks', [
    'id',
    'name',
    'is_active',
    'created_at',
  ]),
  _BackupTable('deliveries', 'deliveries', [
    'id',
    'delivery_date',
    'customer_id',
    'vehicle_id',
    'item_id',
    'quantity',
    'unit',
    'rate',
    'notes',
    'deleted_at',
    'created_by',
    'created_at',
    'updated_at',
    'loads',
    'mark',
    'variant',
    'total',
    'project_id',
  ]),
  _BackupTable('payments', 'payments', [
    'id',
    'customer_id',
    'payment_date',
    'amount',
    'method',
    'notes',
    'deleted_at',
    'created_by',
    'created_at',
    'updated_at',
  ]),
  _BackupTable('payment-allocations', 'payment_allocations', [
    'id',
    'payment_id',
    'delivery_id',
    'amount',
    'created_by',
    'created_at',
  ]),
  _BackupTable('payment-allocation-reversals', 'payment_allocation_reversals', [
    'id',
    'allocation_id',
    'replacement_allocation_id',
    'reason',
    'created_by',
    'created_at',
  ]),
  _BackupTable('cash-accounts', 'cash_accounts', [
    'id',
    'name',
    'kind',
    'is_active',
    'created_by',
    'created_at',
    'updated_at',
  ]),
  _BackupTable('cash-ledger', 'cash_ledger_entries', [
    'id',
    'cash_account_id',
    'entry_type',
    'amount',
    'direction',
    'occurred_at',
    'reference_id',
    'notes',
    'created_by',
    'created_at',
    'deleted_at',
    'deleted_by',
  ]),
  _BackupTable('purchases', 'purchases', [
    'id',
    'purchase_date',
    'supplier',
    'material',
    'quantity',
    'unit',
    'total',
    'method',
    'cash_account_id',
    'notes',
    'created_by',
    'created_at',
    'deleted_at',
    'deleted_by',
  ]),
  _BackupTable('diesel-purchases', 'diesel_purchases', [
    'id',
    'purchase_date',
    'litres',
    'rate',
    'total',
    'pump_reference',
    'cash_account_id',
    'saving',
    'notes',
    'created_by',
    'created_at',
    'deleted_at',
    'deleted_by',
  ]),
  _BackupTable('expenses', 'expenses', [
    'id',
    'expense_date',
    'category',
    'amount',
    'cash_account_id',
    'vehicle_id',
    'project_id',
    'notes',
    'created_by',
    'created_at',
    'deleted_at',
    'deleted_by',
  ]),
  _BackupTable('services', 'services', [
    'id',
    'service_date',
    'category',
    'customer_id',
    'project_id',
    'vehicle_id',
    'quantity',
    'unit',
    'rate',
    'total',
    'notes',
    'created_by',
    'created_at',
    'deleted_at',
    'deleted_by',
  ]),
  _BackupTable('projects', 'projects', [
    'id',
    'name',
    'customer_id',
    'start_date',
    'notes',
    'is_active',
    'created_by',
    'created_at',
    'deleted_at',
    'deleted_by',
  ]),
  _BackupTable('project-costs', 'project_costs', [
    'id',
    'project_id',
    'cost_date',
    'category',
    'amount',
    'notes',
    'created_by',
    'created_at',
    'deleted_at',
    'deleted_by',
  ]),
];
