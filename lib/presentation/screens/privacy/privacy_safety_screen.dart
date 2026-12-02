import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_asset_icon.dart';
import '../../../core/widgets/custom_toggle_tile.dart';
import '../../../core/widgets/trust_badge.dart';
import '../../providers/privacy_provider.dart';

class PrivacySafetyScreen extends StatelessWidget {
  final bool showBackButton;

  const PrivacySafetyScreen({super.key, this.showBackButton = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final privacy = context.watch<PrivacyProvider>();
    final settings = privacy.settings;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: showBackButton,
        title: const Text(
          'Privacy & Safety',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            // 1. Visibility Settings Section
            _buildSectionCard(
              context: context,
              isDark: isDark,
              headerTitle: 'Visibility Settings',
              headerIcon: Icons.remove_red_eye_outlined,
              headerGradient: AppConstants.orangeGradient,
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
            const SizedBox(height: 16),

            // 2. Gender Preferences Section
            _buildSectionCard(
              context: context,
              isDark: isDark,
              headerTitle: 'Gender Preferences',
              headerIcon: Icons.lock_outline_rounded,
              headerGradient: AppConstants.blueGradient,
              children: [
                CustomToggleTile(
                  icon: Icons.lock_person_outlined,
                  iconColor: const Color(0xFF1E88E5),
                  title: 'Enable Gender Lock',
                  subtitle: 'Strictly filter by gender',
                  value: settings.enableGenderLock,
                  onChanged: privacy.setEnableGenderLock,
                ),
                CustomToggleTile(
                  icon: Icons.remove_red_eye_rounded,
                  iconColor: const Color(0xFFFB8C00),
                  title: 'Profile Viewers',
                  subtitle: 'See who viewed your profile',
                  showChevron: true,
                  onTap: () => _showProfileViewersDialog(context),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 3. Trust Badge Level Section
            _buildTrustBadgeCard(context, settings.trustBadgeLevel, isDark),
            const SizedBox(height: 16),

            // 4. Chat Privacy Section
            _buildSectionCard(
              context: context,
              isDark: isDark,
              headerTitle: 'Chat Privacy',
              headerIcon: Icons.chat_bubble_outline_rounded,
              headerAssetIconPath: AppIcons.chat,
              headerGradient: AppConstants.blueGradient,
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
                  icon: Icons.fiber_manual_record_outlined,
                  iconColor: const Color(0xFF4CAF50),
                  title: 'Hide Online Status',
                  subtitle: 'Others won\'t see when you\'re online',
                  value: settings.hideOnlineStatus,
                  onChanged: privacy.setHideOnlineStatus,
                ),
                CustomToggleTile(
                  icon: Icons.done_all_rounded,
                  iconColor: const Color(0xFF2196F3),
                  title: 'Hide Read Receipts',
                  subtitle: 'Others won\'t see blue ticks',
                  value: settings.hideReadReceipts,
                  onChanged: privacy.setHideReadReceipts,
                ),
                CustomToggleTile(
                  icon: Icons.edit_note_rounded,
                  iconColor: const Color(0xFF9C27B0),
                  title: 'Hide Typing Indicator',
                  subtitle: '"typing..." won\'t show to others',
                  value: settings.hideTypingIndicator,
                  onChanged: privacy.setHideTypingIndicator,
                ),
                CustomToggleTile(
                  icon: Icons.camera_alt_outlined,
                  assetIconPath: AppIcons.camera,
                  iconColor: const Color(0xFFFF9800),
                  title: 'Screenshot Alerts',
                  subtitle: 'Get notified when someone screenshots',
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
            const SizedBox(height: 16),

            // 5. Safety & Protection Section
            _buildSectionCard(
              context: context,
              isDark: isDark,
              headerTitle: 'Safety & Protection',
              headerIcon: Icons.shield_rounded,
              headerAssetIconPath: AppIcons.security,
              headerGradient: AppConstants.purpleGradient,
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
                  onTap: () => _showSafeWordDialog(context, privacy),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 6. More Privacy Options
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppConstants.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? const Color(0x22FF2A85) : const Color(0x10000000),
                ),
              ),
              child: Column(
                children: [
                  CustomToggleTile(
                    icon: Icons.lock_outline,
                    iconColor: AppConstants.primaryPink,
                    title: 'Privacy Policy & Guidelines',
                    subtitle: 'Control visibility, incognito mode, and more',
                    showChevron: true,
                    onTap: () => _showInfoDialog(
                      context,
                      'Privacy & Safety Guidelines',
                      'HeartLink is engineered with end-to-end user privacy protections. '
                      'Your personal contact details are never shared with prospective matches without your consent. '
                      'All profile photos are moderated with verified badge hashing.',
                    ),
                  ),
                  CustomToggleTile(
                    icon: Icons.feedback_outlined,
                    iconColor: AppConstants.accentOrange,
                    title: 'Feedback & Support',
                    subtitle: 'Bug report, feature ideas, help',
                    showChevron: true,
                    onTap: () => _showInfoDialog(
                      context,
                      'Feedback & Support',
                      'Have an idea to make HeartLink even safer? We love to hear from our community members. Email support@heartlink.app anytime.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required BuildContext context,
    required bool isDark,
    required String headerTitle,
    required IconData headerIcon,
    String? headerAssetIconPath,
    required LinearGradient headerGradient,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppConstants.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isDark ? const Color(0x22FF2A85) : const Color(0x10000000),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Section Gradient Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(gradient: headerGradient),
            child: Row(
              children: [
                if (headerAssetIconPath != null)
                  AppAssetIcon(headerAssetIconPath, size: 22)
                else
                  Icon(headerIcon, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Text(
                  headerTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),

          // Tile Items
          ...children,
        ],
      ),
    );
  }

  Widget _buildTrustBadgeCard(BuildContext context, String currentLevel, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppConstants.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? const Color(0x22FF2A85) : const Color(0x10000000),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppAssetIcon(AppIcons.security, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Trust Badge Level',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Your verified trust status',
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white60 : Colors.black54,
            ),
          ),
          const SizedBox(height: 12),
          TrustBadge(status: currentLevel, isPill: false),
          const SizedBox(height: 10),
          Text(
            'Complete your profile and get verified to increase your trust level.',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white54 : Colors.black45,
            ),
          ),
        ],
      ),
    );
  }

  void _showSafeWordDialog(BuildContext context, PrivacyProvider privacy) {
    final controller = TextEditingController(text: privacy.settings.emergencySafeWord);
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.emergency_rounded, color: Colors.red),
              SizedBox(width: 8),
              Text('Emergency Safe Word'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Typing this word into any active chat will immediately trigger our instant Safety Shield: '
                'blocking the user, saving forensic log evidence, and reporting them to our moderation team.',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'Safe Word Trigger',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                privacy.setEmergencySafeWord(controller.text.trim());
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryPink),
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showProfileViewersDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Recent Profile Viewers'),
          content: const Text(
            'In Incognito mode, you are invisible to other profile viewer lists. '
            'Currently 14 verified users browsed your profile this week.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          ],
        );
      },
    );
  }

  void _showInfoDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Understood')),
        ],
      ),
    );
  }
}
