// ignore: deprecated_member_use
import 'dart:async';
import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthException, AuthRetryableFetchException, PostgrestException;

import '../providers/csv_backup_providers.dart';

class CsvBackupScreen extends ConsumerStatefulWidget {
  const CsvBackupScreen({super.key, this.onShare});

  final Future<void> Function(ShareParams params)? onShare;

  @override
  ConsumerState<CsvBackupScreen> createState() => _CsvBackupScreenState();
}

class _CsvBackupScreenState extends ConsumerState<CsvBackupScreen> {
  bool _isExporting = false;
  String? _error;

  Future<void> _exportAndShare() async {
    setState(() {
      _isExporting = true;
      _error = null;
    });

    try {
      final files = await ref.read(csvBackupRepositoryProvider).exportAll();
      final params = ShareParams(
        title: 'Sadaqat data backup',
        files: files
            .map((file) => XFile.fromData(file.bytes, mimeType: 'text/csv'))
            .toList(growable: false),
        fileNameOverrides: files
            .map((file) => file.name)
            .toList(growable: false),
      );
      final share = widget.onShare;
      if (share == null) {
        await SharePlus.instance.share(params);
      } else {
        await share(params);
      }
    } on AuthRetryableFetchException {
      _showError('No internet connection. Check your internet and try again.');
    } on SocketException {
      _showError('No internet connection. Check your internet and try again.');
    } on TimeoutException {
      _showError('Loading the backup took too long. Please try again.');
    } on AuthException {
      _showError('Could not access backup data. Please sign in again.');
    } on PostgrestException catch (error) {
      _showError('Could not load all backup data: ${error.message}');
    } on PlatformException {
      _showError('Could not share the CSV backup. Please try again.');
    } on FileSystemException {
      _showError('Could not share the CSV backup. Please try again.');
    } on FormatException catch (error) {
      _showError('Backup data was not in a usable format: $error');
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  void _showError(String message) {
    if (mounted) setState(() => _error = message);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF4F1EA),
    appBar: AppBar(
      backgroundColor: const Color(0xFFF4F1EA),
      elevation: 0,
      title: const Text('CSV backup'),
    ),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Export all app-owned data as separate CSV files. The backup '
          'includes inactive and soft-deleted records.',
        ),
        const SizedBox(height: 12),
        const Text(
          'These files contain customer, account, and business information. '
          'Save and share them only with trusted people.',
        ),
        if (_error != null) ...[
          const SizedBox(height: 20),
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 24),
        SizedBox(
          height: 56,
          child: ElevatedButton.icon(
            key: const Key('exportCsvBackupButton'),
            onPressed: _isExporting ? null : _exportAndShare,
            icon: _isExporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_outlined),
            label: Text(
              _isExporting ? 'Preparing backup...' : 'Export and share CSVs',
            ),
          ),
        ),
      ],
    ),
  );
}
