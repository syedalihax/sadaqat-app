// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../providers/app_lock_provider.dart';
import 'app_lock_screen.dart';

class AppLockLifecycleGate extends ConsumerStatefulWidget {
  const AppLockLifecycleGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLockLifecycleGate> createState() =>
      _AppLockLifecycleGateState();
}

class _AppLockLifecycleGateState extends ConsumerState<AppLockLifecycleGate>
    with WidgetsBindingObserver {
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkInitialLock());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _checkInitialLock() async {
    final signedIn = Supabase.instance.client.auth.currentSession != null;
    if (!signedIn) return;
    final service = ref.read(appLockServiceProvider);
    if (!await service.hasPin()) return;
    final shouldLock = await service.shouldLockAfterResume();
    if (mounted && shouldLock) setState(() => _locked = true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final service = ref.read(appLockServiceProvider);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.inactive) {
      service.recordPausedAt(DateTime.now());
      return;
    }
    if (state == AppLifecycleState.resumed) {
      service.shouldLockAfterResume().then((shouldLock) async {
        if (!shouldLock) return;
        final signedIn = Supabase.instance.client.auth.currentSession != null;
        if (!signedIn) return;
        if (!await service.hasPin()) return;
        if (mounted) setState(() => _locked = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_locked) return widget.child;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: AppLockScreen(
        onUnlocked: () {
          if (mounted) setState(() => _locked = false);
        },
      ),
    );
  }
}
