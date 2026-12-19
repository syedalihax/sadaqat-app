// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../notifications/notification_state.dart';
import '../theme/app_colors.dart';

class StitchHeader extends StatelessWidget {
  const StitchHeader({
    super.key,
    this.title,
    this.urduTitle,
    this.profileName,
    this.onBack,
    this.onProfile,
    this.actions = const [],
    this.margin = EdgeInsets.zero,
    this.urduColor = AppColors.goldBright,
    this.titleSize = 18,
    this.urduSize = 12,
  });

  final String? title;
  final String? urduTitle;
  final String? profileName;
  final VoidCallback? onBack;
  final VoidCallback? onProfile;
  final List<Widget> actions;
  final EdgeInsetsGeometry margin;
  final Color urduColor;
  final double titleSize;
  final double urduSize;

  @override
  Widget build(BuildContext context) {
    final rightActions = actions.isEmpty
        ? const [SizedBox(width: 40, height: 40)]
        : actions;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        margin: margin,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: const BoxDecoration(
          color: AppColors.navyDeep,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Color(0x4D141A26),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: profileName != null
            ? Row(
                children: [
                  StitchHeaderButton(
                    icon: Icons.person_outline_rounded,
                    onPressed: onProfile,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      profileName!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ...rightActions,
                ],
              )
            : Row(
                children: [
                  onBack == null
                      ? const SizedBox(width: 40, height: 40)
                      : StitchHeaderButton(
                          icon: Icons.arrow_back_ios_new_rounded,
                          onPressed: onBack,
                        ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (title != null)
                          Text(
                            title!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: titleSize,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        if (urduTitle != null)
                          Text(
                            urduTitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              color: urduColor,
                              fontSize: urduSize,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ...rightActions,
                ],
              ),
      ),
    );
  }
}

class StitchHeaderButton extends StatelessWidget {
  const StitchHeaderButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.color = Colors.white,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white.withValues(alpha: 0.14),
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onPressed,
      child: SizedBox(
        width: 40,
        height: 40,
        child: Icon(icon, color: color, size: 22),
      ),
    ),
  );
}

class StitchNotificationButton extends StatelessWidget {
  const StitchNotificationButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: unreadNotifications,
    builder: (context, unread, _) => SizedBox(
      width: 40,
      height: 40,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          StitchHeaderButton(
            icon: Icons.notifications_none_rounded,
            onPressed: () {
              clearUnreadNotifications();
              onPressed?.call();
            },
          ),
          if (unread)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.goldBright,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.navyDeep, width: 2),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
