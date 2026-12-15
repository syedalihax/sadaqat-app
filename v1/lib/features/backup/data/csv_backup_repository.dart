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
    'kind',
    'is_active',
    'created_at',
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
    'loads',
    'quantity',
    'unit',
    'rate',
    'mark',
    'variant',
    'total',
    'notes',
    'deleted_at',
    'created_by',
    'created_at',
    'updated_at',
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
];
