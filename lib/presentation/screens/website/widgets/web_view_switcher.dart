import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_asset_icon.dart';

enum WebDatingView { browseGrid, swipeDeck, matches, safetyCenter }

class WebViewSwitcher extends StatelessWidget {
  final WebDatingView currentView;
  final ValueChanged<WebDatingView> onViewChanged;
  final bool isDark;

  const WebViewSwitcher({
    super.key,
    required this.currentView,
    required this.onViewChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildViewPill(
                  view: WebDatingView.browseGrid,
                  title: 'Browse Singles',
                  icon: Icons.grid_view_rounded,
                ),
                const SizedBox(width: 10),
                _buildViewPill(
                  view: WebDatingView.swipeDeck,
                  title: 'Swipe Deck (Image 1)',
                  icon: Icons.style_rounded,
                ),
                const SizedBox(width: 10),
                _buildViewPill(
                  view: WebDatingView.matches,
                  title: 'Connections (Image 3)',
                  icon: Icons.favorite_rounded,
                ),
                const SizedBox(width: 10),
                _buildViewPill(
                  view: WebDatingView.safetyCenter,
                  title: 'Safety Center (Image 2)',
                  icon: Icons.shield_rounded,
                  assetIconPath: AppIcons.security,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildViewPill({
    required WebDatingView view,
    required String title,
    required IconData icon,
    String? assetIconPath,
  }) {
    final isSelected = currentView == view;

    if (isSelected) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: AppConstants.primaryGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppConstants.primaryPink.withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (assetIconPath != null)
              AppAssetIcon(assetIconPath, size: 16)
            else
              Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      );
    }

    return InkWell(
      onTap: () => onViewChanged(view),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF221634) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (assetIconPath != null)
              AppAssetIcon(assetIconPath, size: 16)
            else
              Icon(icon, size: 16, color: isDark ? Colors.white70 : const Color(0xFF475569)),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: isDark ? Colors.white70 : const Color(0xFF475569),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
