import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthException, AuthRetryableFetchException, PostgrestException;

class ConnectionScreen extends StatefulWidget {
  const ConnectionScreen({
    super.key,
    required this.isConfigured,
    required this.onCheckConnection,
    this.onSignOut,
  });

  final bool isConfigured;
  final Future<void> Function() onCheckConnection;
  final Future<void> Function()? onSignOut;

  @override
  State<ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends State<ConnectionScreen> {
  bool _isChecking = false;
  bool _isSigningOut = false;
  String? _resultMessage;

  Future<void> _checkConnection() async {
    setState(() {
      _isChecking = true;
      _resultMessage = null;
    });

    try {
      await widget.onCheckConnection();
      _setResult('Supabase connection successful.');
    } on PostgrestException {
      _setResult(
        'Supabase responded, but the database request failed. '
        'Check the setup and public anon key.',
      );
    } on IOException {
      _setResult(
        'Could not reach Supabase. Check your internet connection and URL.',
      );
    } on TimeoutException {
      _setResult('Supabase took too long to respond. Try again.');
    } on FormatException {
      _setResult('Supabase sent an invalid response. Check the URL and setup.');
    } finally {
      if (mounted) {
        setState(() => _isChecking = false);
      }
    }
  }

  Future<void> _signOut() async {
    final signOut = widget.onSignOut;
    if (signOut == null) return;

    setState(() {
      _isSigningOut = true;
      _resultMessage = null;
    });

    try {
      await signOut();
    } on AuthRetryableFetchException {
      _setResult('No internet connection. Check your internet and try again.');
    } on AuthException {
      _setResult('Could not log out. Please try again.');
    } on IOException {
      _setResult('No internet connection. Check your internet and try again.');
    } on TimeoutException {
      _setResult('Logout took too long. Try again.');
    } finally {
      if (mounted) {
        setState(() => _isSigningOut = false);
      }
    }
  }

  void _setResult(String message) {
    if (mounted) {
      setState(() => _resultMessage = message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Supabase connection'),
        actions: [
          if (widget.onSignOut != null)
            IconButton(
              tooltip: 'Log out',
              onPressed: _isChecking || _isSigningOut ? null : _signOut,
              icon: _isSigningOut
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.logout),
            ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.isConfigured
                    ? 'Supabase settings are ready.'
                    : 'Supabase settings are missing or invalid.',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              if (!widget.isConfigured) ...[
                const SizedBox(height: 12),
                const Text(
                  'Start the app with SUPABASE_URL and SUPABASE_ANON_KEY.',
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: !widget.isConfigured || _isChecking || _isSigningOut
                    ? null
                    : _checkConnection,
                icon: _isChecking
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.cloud_outlined),
                label: Text(_isChecking ? 'Checking...' : 'Check connection'),
              ),
              if (_resultMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  _resultMessage!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
