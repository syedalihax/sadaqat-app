// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class ClayCard extends StatelessWidget {
  const ClayCard({
    super.key,
    required this.child,
    this.backgroundColor = AppColors.surfaceCard,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
    this.boxShadow,
  });

  final Widget child;
  final Color backgroundColor;
  final EdgeInsetsGeometry padding;
  final double radius;
  final List<BoxShadow>? boxShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radius),
        boxShadow:
            boxShadow ??
            const [
              BoxShadow(
                color: Color(0x1F1F2329),
                blurRadius: 24,
                offset: Offset(0, 12),
                spreadRadius: -8,
              ),
              BoxShadow(
                color: Color(0xD9FFFFFF),
                blurRadius: 5,
                offset: Offset(0, 2),
                spreadRadius: 0,
              ),
            ],
      ),
      child: child,
    );
  }
}
