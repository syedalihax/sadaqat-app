import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sadaqat_app/features/backup/data/csv_backup_file.dart';
import 'package:sadaqat_app/features/backup/data/csv_backup_repository.dart';
import 'package:sadaqat_app/features/backup/providers/csv_backup_providers.dart';
import 'package:sadaqat_app/features/backup/ui/csv_backup_screen.dart';

void main() {
  testWidgets('shares all timestamped CSV backup files', (tester) async {
    final repository = _FakeCsvBackupRepository();
    ShareParams? sharedParams;
    await _openBackup(
      tester,
      repository,
      onShare: (params) async {
        sharedParams = params;
      },
    );

    await tester.tap(find.byKey(const Key('exportCsvBackupButton')));
    await tester.pumpAndSettle();

    expect(sharedParams, isNotNull);
    expect(sharedParams!.title, 'Sadaqat data backup');
    expect(sharedParams!.files, hasLength(8));
    expect(sharedParams!.fileNameOverrides, hasLength(8));
    expect(
      sharedParams!.fileNameOverrides!.first,
      matches(RegExp(r'^sadaqat-backup-\d{8}-\d{6}-profiles\.csv$')),
    );
    expect(sharedParams!.files!.first.mimeType, 'text/csv');
    final csvBytes = await sharedParams!.files!.first.readAsBytes();
    expect(csvBytes.take(3), [0xEF, 0xBB, 0xBF]);
    expect(utf8.decode(csvBytes), startsWith('"id","name"\r\n'));
  });

  testWidgets('shows progress while the backup is being fetched', (
    tester,
  ) async {
    final repository = _FakeCsvBackupRepository();
    final completer = Completer<List<CsvBackupFile>>();
    repository.result = completer.future;
    await _openBackup(tester, repository, onShare: (params) async {});

    await tester.tap(find.byKey(const Key('exportCsvBackupButton')));
    await tester.pump();

    expect(find.text('Preparing backup...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(_backupFiles);
    await tester.pumpAndSettle();
  });

  testWidgets('shows a clear message when the backup cannot load offline', (
    tester,
  ) async {
    final repository = _FakeCsvBackupRepository()..shouldFail = true;
    await _openBackup(tester, repository);

    await tester.tap(find.byKey(const Key('exportCsvBackupButton')));
    await tester.pumpAndSettle();

    expect(
      find.text('No internet connection. Check your internet and try again.'),
      findsOneWidget,
    );
    expect(find.text('Export and share CSVs'), findsOneWidget);
  });

  testWidgets('shows an error when the Android share sheet fails', (
    tester,
  ) async {
    final repository = _FakeCsvBackupRepository();
    await _openBackup(
      tester,
      repository,
      onShare: (params) async {
        throw PlatformException(code: 'share_failed');
      },
    );

    await tester.tap(find.byKey(const Key('exportCsvBackupButton')));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not share the CSV backup. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Export and share CSVs'), findsOneWidget);
  });
}

Future<void> _openBackup(
  WidgetTester tester,
  _FakeCsvBackupRepository repository, {
  Future<void> Function(ShareParams params)? onShare,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [csvBackupRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(home: CsvBackupScreen(onShare: onShare)),
    ),
  );
  await tester.pumpAndSettle();
}

class _FakeCsvBackupRepository implements CsvBackupRepository {
  bool shouldFail = false;
  Future<List<CsvBackupFile>>? result;

  @override
  Future<List<CsvBackupFile>> exportAll() {
    if (shouldFail) throw const SocketException('No internet.');
    return result ?? Future.value(_backupFiles);
  }
}

final _backupFiles = List.generate(
  8,
  (index) => CsvBackupFile(
    name:
        'sadaqat-backup-20261207-120000-${['profiles', 'customers', 'vehicles', 'items', 'item-prices', 'brick-marks', 'deliveries', 'payments'][index]}.csv',
    bytes: encodeCsvRows(
      ['id', 'name'],
      [
        {'id': 'id-$index', 'name': 'Record $index'},
      ],
    ),
  ),
);
