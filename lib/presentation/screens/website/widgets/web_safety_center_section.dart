import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_asset_icon.dart';
import '../../../../core/widgets/custom_toggle_tile.dart';
import '../../../providers/privacy_provider.dart';

class WebSafetyCenterSection extends StatelessWidget {
  final bool isDark;

  const WebSafetyCenterSection({
    super.key,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final privacy = context.watch<PrivacyProvider>();
    final settings = privacy.settings;
    final isMobile = MediaQuery.sizeOf(context).width < 600;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Privacy & Safety Center',
              style: TextStyle(
                fontSize: isMobile ? 22 : 30,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Your Privacy. Your Choice. Control who sees your profile, photos, and chats.',
              style: TextStyle(
                fontSize: isMobile ? 13 : 15,
                color: isDark ? Colors.white60 : const Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 20),
            _buildSettingsBox(
              title: 'Visibility Settings',
              icon: Icons.remove_red_eye_outlined,
              gradient: AppConstants.orangeGradient,
              children: [
                CustomToggleTile(
                  icon: Icons.people_outline_rounded,
                  iconColor: const Color(0xFFFF4081),
                  title: 'Show Profile',
                  subtitle: 'Allow others to discover you',
                  value: settings.showProfile,
                  onChanged: privacy.setShowProfile,
                ),
                CustomToggleTile(
                  icon: Icons.photo_camera_back_outlined,
                  iconColor: const Color(0xFFFF5252),
                  title: 'Show Photos',
                  subtitle: 'Display photos to matches only',
                  value: settings.showPhotos,
                  onChanged: privacy.setShowPhotos,
                ),
                CustomToggleTile(
                  icon: Icons.visibility_off_outlined,
                  iconColor: const Color(0xFF9E9E9E),
                  title: 'Incognito Mode',
                  subtitle: 'Browse without being seen',
                  value: settings.incognitoMode,
                  onChanged: privacy.setIncognitoMode,
                ),
              ],
            ),
            const SizedBox(height: 18),
            _buildSettingsBox(
              title: 'Chat Privacy & Anti-Harassment',
              icon: Icons.chat_bubble_outline_rounded,
              assetIconPath: AppIcons.chat,
              gradient: AppConstants.blueGradient,
              children: [
                CustomToggleTile(
                  icon: Icons.call_outlined,
                  assetIconPath: AppIcons.telephoneCall,
                  iconColor: const Color(0xFFE91E63),
                  title: 'Hide Phone Number',
                  subtitle: 'Matches won\'t see your number',
                  value: settings.hidePhoneNumber,
                  onChanged: privacy.setHidePhoneNumber,
                ),
                CustomToggleTile(
                  icon: Icons.camera_alt_outlined,
                  assetIconPath: AppIcons.camera,
                  iconColor: const Color(0xFFFF9800),
                  title: 'Screenshot Alerts',
                  subtitle: 'Get notified instantly when someone screenshots',
                  value: settings.screenshotAlerts,
                  onChanged: privacy.setScreenshotAlerts,
                ),
                CustomToggleTile(
                  icon: Icons.schedule_rounded,
                  iconColor: const Color(0xFF607D8B),
                  title: 'Disappearing Messages',
                  subtitle: 'Auto-delete after set time',
                  value: settings.disappearingMessages,
                  onChanged: privacy.setDisappearingMessages,
                ),
                CustomToggleTile(
                  icon: Icons.blur_on_rounded,
                  iconColor: const Color(0xFFD81B60),
                  title: 'Blur Photos for Non-Matches',
                  subtitle: 'Only matches see clear photos',
                  value: settings.blurPhotosForNonMatches,
                  onChanged: privacy.setBlurPhotosForNonMatches,
                ),
              ],
            ),
            const SizedBox(height: 18),
            _buildSettingsBox(
              title: 'Safety & Protection Shield',
              icon: Icons.shield_rounded,
              assetIconPath: AppIcons.security,
              gradient: AppConstants.purpleGradient,
              children: [
                CustomToggleTile(
                  icon: Icons.nightlight_round,
                  assetIconPath: AppIcons.moon,
                  iconColor: const Color(0xFF9C27B0),
                  title: 'Night Safety Mode',
                  subtitle: '1AM-6AM new matches can\'t message',
                  value: settings.nightSafetyMode,
                  onChanged: privacy.setNightSafetyMode,
                ),
                CustomToggleTile(
                  icon: Icons.emergency_rounded,
                  iconColor: const Color(0xFFF44336),
                  title: 'Emergency Safe Word',
                  subtitle: 'Type "${settings.emergencySafeWord}" to instantly block & report',
                  showChevron: true,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Safe Word "${settings.emergencySafeWord}" is actively armed!')),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsBox({
    required String title,
    required IconData icon,
    String? assetIconPath,
    required LinearGradient gradient,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppConstants.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? const Color(0x22FF2A85) : const Color(0x10000000),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(gradient: gradient),
            child: Row(
              children: [
                if (assetIconPath != null)
                  AppAssetIcon(assetIconPath, size: 22)
                else
                  Icon(icon, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}
