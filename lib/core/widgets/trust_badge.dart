import 'package:flutter/material.dart';

class TrustBadge extends StatelessWidget {
  final String status;
  final bool isPill;

  const TrustBadge({
    super.key,
    required this.status,
    this.isPill = true,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    IconData icon;

    final lower = status.toLowerCase();
    if (lower.contains('low')) {
      bgColor = const Color(0xFFFDE8E8);
      textColor = const Color(0xFFE02424);
      icon = Icons.shield_outlined;
    } else if (lower.contains('high') || lower.contains('verified')) {
      bgColor = const Color(0xFFFFE082).withValues(alpha: 0.25);
      textColor = const Color(0xFFFFB300);
      icon = Icons.verified_user_rounded;
    } else {
      bgColor = const Color(0xFFFFF3CD);
      textColor = const Color(0xFFB78103);
      icon = Icons.shield_rounded;
    }

    if (isPill) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: textColor.withValues(alpha: 0.5), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: textColor),
            const SizedBox(width: 4),
            Text(
              status,
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: textColor),
          const SizedBox(width: 6),
          Text(
            status,
            style: TextStyle(
              color: textColor,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
