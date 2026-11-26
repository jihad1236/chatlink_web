import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../providers/discovery_provider.dart';
import 'web_dating_card.dart';

class WebSwipeDeckSection extends StatelessWidget {
  final bool isDark;

  const WebSwipeDeckSection({
    super.key,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final discovery = context.watch<DiscoveryProvider>();
    final profile = discovery.currentProfile;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isMobile = screenWidth < 600;

    if (profile == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              const Icon(Icons.celebration_rounded, color: AppConstants.primaryPink, size: 54),
              const SizedBox(height: 12),
              const Text('You have reviewed all current profiles!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: discovery.reset,
                style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryPink),
                child: const Text('Reset Deck', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    final cardHeight = (screenHeight * 0.58).clamp(380.0, 560.0);
    final cardMaxWidth = isMobile ? screenWidth - 32 : 440.0;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: cardMaxWidth),
        child: Column(
          children: [
            SizedBox(
              height: cardHeight,
              child: WebDatingCard(profile: profile, isDark: isDark),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildDeckActionButton(
                  icon: Icons.replay_rounded,
                  color: const Color(0xFFFFB300),
                  onPressed: discovery.canRewind ? discovery.rewind : null,
                  size: isMobile ? 44 : 50,
                ),
                SizedBox(width: isMobile ? 12 : 16),
                _buildDeckActionButton(
                  icon: Icons.close_rounded,
                  color: const Color(0xFFFF3366),
                  onPressed: discovery.swipePass,
                  size: isMobile ? 52 : 60,
                ),
                SizedBox(width: isMobile ? 12 : 16),
                _buildDeckActionButton(
                  icon: Icons.star_rounded,
                  color: const Color(0xFF2979FF),
                  onPressed: discovery.swipeSuperLike,
                  size: isMobile ? 44 : 50,
                ),
                SizedBox(width: isMobile ? 12 : 16),
                _buildDeckActionButton(
                  icon: Icons.favorite_rounded,
                  color: const Color(0xFF00E676),
                  onPressed: discovery.swipeLike,
                  size: isMobile ? 52 : 60,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeckActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback? onPressed,
    double size = 50,
  }) {
    final isEnabled = onPressed != null;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: isEnabled ? 0.16 : 0.05),
        border: Border.all(
          color: isEnabled ? color : Colors.grey.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: IconButton(
        icon: Icon(icon, color: isEnabled ? color : Colors.grey),
        onPressed: onPressed,
      ),
    );
  }
}
