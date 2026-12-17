// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class ClayIconButton extends StatelessWidget {
  const ClayIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: Material(
        color: AppColors.surfaceCard,
        shape: const CircleBorder(),
        elevation: 4,
        shadowColor: const Color(0x1F1F2329),
        child: IconButton(
          onPressed: onPressed,
          icon: Icon(icon, size: 20, color: AppColors.ink),
        ),
      ),
    );
  }
}
