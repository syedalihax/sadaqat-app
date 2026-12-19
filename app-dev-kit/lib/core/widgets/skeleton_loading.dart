// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class SkeletonLoading extends StatefulWidget {
  const SkeletonLoading({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<SkeletonLoading> createState() => _SkeletonLoadingState();
}

class _SkeletonLoadingState extends State<SkeletonLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final shift = (_controller.value * 2) - 1;
          return _SkeletonScope(
            position: shift,
            child: child ?? const SizedBox.shrink(),
          );
        },
        child: widget.child,
      ),
    );
  }
}

class _SkeletonScope extends InheritedWidget {
  const _SkeletonScope({
    required this.position,
    required super.child,
  });

  final double position;

  static double positionOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_SkeletonScope>()?.position ?? 0;
  }

  @override
  bool updateShouldNotify(_SkeletonScope oldWidget) =>
      oldWidget.position != position;
}

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 8,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final position = _SkeletonScope.positionOf(context);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment(position - 1, 0),
          end: Alignment(position + 1, 0),
          colors: const [
            AppColors.surfaceSoft,
            Color(0xFFF8F5EF),
            AppColors.surfaceSoft,
          ],
          stops: const [0, 0.5, 1],
        ),
      ),
    );
  }
}

class SkeletonCard extends StatelessWidget {
  const SkeletonCard({
    super.key,
    this.height = 120,
    this.radius = 24,
  });

  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A1F2329),
            blurRadius: 18,
            offset: Offset(0, 8),
            spreadRadius: -8,
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: 140, height: 14, radius: 7),
          SizedBox(height: 10),
          SkeletonBox(height: 24, radius: 8),
          SizedBox(height: 10),
          SkeletonBox(width: 210, height: 12, radius: 6),
        ],
      ),
    );
  }
}

class SkeletonList extends StatelessWidget {
  const SkeletonList({
    super.key,
    this.itemCount = 5,
  });

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A1F2329),
            blurRadius: 18,
            offset: Offset(0, 8),
            spreadRadius: -8,
          ),
        ],
      ),
      child: Column(
        children: [
          for (var index = 0; index < itemCount; index++) ...[
            if (index > 0)
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.surfaceSoft,
              ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  SkeletonBox(width: 34, height: 34, radius: 17),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(width: 150, height: 12, radius: 6),
                        SizedBox(height: 8),
                        SkeletonBox(width: 110, height: 10, radius: 5),
                      ],
                    ),
                  ),
                  SizedBox(width: 10),
                  SkeletonBox(width: 62, height: 14, radius: 7),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class SkeletonGrid extends StatelessWidget {
  const SkeletonGrid({
    super.key,
    this.columns = 3,
    this.itemCount = 6,
  });

  final int columns;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: columns == 3 ? 1.08 : 1.35,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SkeletonBox(width: 42, height: 42, radius: 21),
            SizedBox(height: 8),
            SkeletonBox(width: 78, height: 10, radius: 5),
          ],
        ),
      ),
    );
  }
}
