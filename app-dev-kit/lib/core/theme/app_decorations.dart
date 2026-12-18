// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppDecorations {
  static const double radiusClay = 24;
  static const double radiusClaySm = 16;

  static const List<BoxShadow> clay = [
    BoxShadow(
      color: Color(0x1A1F2329),
      blurRadius: 22,
      offset: Offset(0, 10),
      spreadRadius: -8,
    ),
  ];

  static const List<BoxShadow> clayNavy = [
    BoxShadow(
      color: Color(0x4D141A26),
      blurRadius: 24,
      offset: Offset(0, 12),
      spreadRadius: -8,
    ),
  ];

  static BoxDecoration clayCard({
    Color color = AppColors.surfaceCard,
    double radius = radiusClay,
  }) => BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: clay,
  );

  static BoxDecoration clayTile({Color color = AppColors.surfaceCard}) =>
      clayCard(color: color, radius: radiusClaySm);

  static BoxDecoration clayInput() => BoxDecoration(
    color: AppColors.surfaceSoft,
    borderRadius: BorderRadius.circular(radiusClaySm),
  );
}
