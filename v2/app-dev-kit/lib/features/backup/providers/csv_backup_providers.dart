import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/csv_backup_repository.dart';

final csvBackupRepositoryProvider = Provider<CsvBackupRepository>(
  (ref) => CsvBackupRepository(Supabase.instance.client),
);
