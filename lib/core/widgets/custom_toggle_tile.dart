import 'package:flutter/material.dart';
import 'app_asset_icon.dart';

class CustomToggleTile extends StatelessWidget {
  final IconData icon;
  final String? assetIconPath;
  final Color iconColor;
  final Color? iconBgColor;
  final String title;
  final String? subtitle;
  final bool? value;
  final ValueChanged<bool>? onChanged;
  final VoidCallback? onTap;
  final bool showChevron;
  final Widget? trailing;

  const CustomToggleTile({
    super.key,
    required this.icon,
    this.assetIconPath,
    required this.iconColor,
    this.iconBgColor,
    required this.title,
    this.subtitle,
    this.value,
    this.onChanged,
    this.onTap,
    this.showChevron = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final defaultIconBg = iconBgColor ??
        (isDark ? iconColor.withValues(alpha: 0.15) : iconColor.withValues(alpha: 0.1));

    return InkWell(
      onTap: onTap ?? (onChanged != null && value != null ? () => onChanged!(!value!) : null),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: defaultIconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: assetIconPath != null
                  ? Center(child: AppAssetIcon(assetIconPath!, size: 22))
                  : Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF1F2937),
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white60 : const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (value != null && onChanged != null)
              Switch(
                value: value!,
                onChanged: onChanged,
              )
            else if (showChevron)
              Icon(
                Icons.chevron_right_rounded,
                color: isDark ? Colors.white38 : const Color(0xFF9CA3AF),
              ),
          ],
        ),
      ),
    );
  }
}
