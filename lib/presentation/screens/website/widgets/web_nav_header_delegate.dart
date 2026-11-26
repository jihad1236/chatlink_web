import 'package:flutter/material.dart';

class WebNavHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;
  final bool isDark;

  const WebNavHeaderDelegate({
    required this.child,
    this.height = 68.0,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF140B1F) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0x22FF2A85) : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  @override
  double get maxExtent => height;

  @override
  double get minExtent => height;

  @override
  bool shouldRebuild(covariant WebNavHeaderDelegate oldDelegate) {
    return child != oldDelegate.child || isDark != oldDelegate.isDark;
  }
}
