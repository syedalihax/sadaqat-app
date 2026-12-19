import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../notifications/notification_state.dart';
import '../theme/app_colors.dart';

enum AppNotificationType { success, warning, error, info }

class AppNotification {
  const AppNotification._();

  static OverlayEntry? _entry;

  static void show(
    BuildContext context,
    String message, {
    AppNotificationType type = AppNotificationType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    markNotificationUnread();
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      throw FlutterError('AppNotification requires a root Overlay.');
    }

    _entry?.remove();
    _entry?.dispose();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _TopNotification(
        message: message,
        type: type,
        duration: duration,
        onDismiss: () {
          if (!identical(_entry, entry)) return;
          _entry = null;
          entry.remove();
          entry.dispose();
        },
      ),
    );
    _entry = entry;
    overlay.insert(entry);
  }
}

class _TopNotification extends StatefulWidget {
  const _TopNotification({
    required this.message,
    required this.type,
    required this.duration,
    required this.onDismiss,
  });

  final String message;
  final AppNotificationType type;
  final Duration duration;
  final VoidCallback onDismiss;

  @override
  State<_TopNotification> createState() => _TopNotificationState();
}

class _TopNotificationState extends State<_TopNotification> {
  Timer? _hideTimer;
  Timer? _removeTimer;
  bool _visible = false;
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
    _hideTimer = Timer(widget.duration, _dismiss);
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _removeTimer?.cancel();
    super.dispose();
  }

  void _dismiss() {
    if (_dismissing || !mounted) return;
    _dismissing = true;
    _hideTimer?.cancel();
    setState(() => _visible = false);
    _removeTimer = Timer(const Duration(milliseconds: 220), widget.onDismiss);
  }

  Color get _accentColor => switch (widget.type) {
    AppNotificationType.success => AppColors.tealBrand,
    AppNotificationType.warning => AppColors.amberDark,
    AppNotificationType.error => AppColors.terracotta,
    AppNotificationType.info => AppColors.charcoal,
  };

  Color get _tintColor => switch (widget.type) {
    AppNotificationType.success => AppColors.tealClay,
    AppNotificationType.warning => AppColors.amberClay,
    AppNotificationType.error => AppColors.terracottaClay,
    AppNotificationType.info => AppColors.surfaceSoft,
  };

  IconData get _icon => switch (widget.type) {
    AppNotificationType.success => Icons.check_circle_outline_rounded,
    AppNotificationType.warning => Icons.warning_amber_rounded,
    AppNotificationType.error => Icons.error_outline_rounded,
    AppNotificationType.info => Icons.info_outline_rounded,
  };

  @override
  Widget build(BuildContext context) => Positioned(
    top: 0,
    left: 0,
    right: 0,
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SizedBox(
              width: double.infinity,
              child: Semantics(
                liveRegion: true,
                child: AnimatedSlide(
                  offset: _visible ? Offset.zero : const Offset(0, -0.35),
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  child: AnimatedOpacity(
                    opacity: _visible ? 1 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Container(
                      key: const ValueKey('appNotification'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: _tintColor, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.charcoal.withValues(alpha: 0.14),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: _tintColor,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(_icon, color: _accentColor, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              widget.message,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.ink,
                                fontSize: 14,
                                height: 1.35,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            onPressed: _dismiss,
                            tooltip: 'Dismiss',
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            padding: EdgeInsets.zero,
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
