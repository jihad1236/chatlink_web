import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_asset_icon.dart';

class WebSafetyFeaturesSection extends StatelessWidget {
  final bool isDark;

  const WebSafetyFeaturesSection({
    super.key,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF130920) : const Color(0xFFFDF8FB),
        border: Border(
          top: BorderSide(color: isDark ? const Color(0x22FF2A85) : const Color(0x15FF2A85)),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  gradient: AppConstants.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Key Features',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Engineered for Safety, Authenticity & Peace of Mind',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppConstants.textDarkPrimary,
                ),
              ),
              const SizedBox(height: 32),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 800;
                  final isSmall = constraints.maxWidth < 520;
                  return GridView.count(
                    crossAxisCount: isWide ? 4 : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: isSmall ? 10 : 16,
                    mainAxisSpacing: isSmall ? 10 : 16,
                    childAspectRatio: isWide ? 1.4 : (isSmall ? 1.05 : 1.25),
                    children: [
                      _buildFeatureTile(
                        icon: Icons.verified_user_rounded,
                        assetIconPath: AppIcons.verify,
                        title: 'Verified Profiles',
                        desc: 'Real & genuine people only',
                        isSmall: isSmall,
                      ),
                      _buildFeatureTile(
                        icon: Icons.lock_outline_rounded,
                        assetIconPath: AppIcons.security,
                        title: 'Privacy & Safety',
                        desc: 'Your data & chats stay private',
                        isSmall: isSmall,
                      ),
                      _buildFeatureTile(
                        icon: Icons.chat_bubble_outline_rounded,
                        assetIconPath: AppIcons.chat,
                        title: 'Smart Chat',
                        desc: 'Connect & chat instantly',
                        isSmall: isSmall,
                      ),
                      _buildFeatureTile(
                        icon: Icons.camera_alt_outlined,
                        assetIconPath: AppIcons.camera,
                        title: 'Screenshot Alerts',
                        desc: 'Get notified instantly',
                        isSmall: isSmall,
                      ),
                      _buildFeatureTile(
                        icon: Icons.nightlight_round,
                        assetIconPath: AppIcons.moon,
                        title: 'Night Safety Mode',
                        desc: 'Stay safer with smart time control',
                        isSmall: isSmall,
                      ),
                      _buildFeatureTile(
                        icon: Icons.visibility_off_outlined,
                        title: 'Incognito Mode',
                        desc: 'Browse anonymously',
                        isSmall: isSmall,
                      ),
                      _buildFeatureTile(
                        icon: Icons.female_rounded,
                        assetIconPath: AppIcons.female,
                        tintAsset: true,
                        title: 'Ladies First',
                        desc: 'Girls can message first',
                        isSmall: isSmall,
                      ),
                      _buildFeatureTile(
                        icon: Icons.workspace_premium_rounded,
                        assetIconPath: AppIcons.crown,
                        title: 'HeartLink Premium',
                        desc: 'Unlock exclusive features & more',
                        isSmall: isSmall,
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureTile({
    required IconData icon,
    String? assetIconPath,
    bool tintAsset = false,
    required String title,
    required String desc,
    bool isSmall = false,
  }) {
    return Container(
      padding: EdgeInsets.all(isSmall ? 12 : 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C112C) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? const Color(0x33FF2A85) : const Color(0x15FF2A85),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(isSmall ? 6 : 8),
            decoration: BoxDecoration(
              color: AppConstants.primaryPink.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: assetIconPath != null
                ? AppAssetIcon(
                    assetIconPath,
                    size: isSmall ? 18 : 22,
                    color: tintAsset ? AppConstants.primaryPink : null,
                  )
                : Icon(icon, color: AppConstants.primaryPink, size: isSmall ? 18 : 22),
          ),
          SizedBox(height: isSmall ? 6 : 10),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isSmall ? 12 : 14,
              color: isDark ? Colors.white : AppConstants.textDarkPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            desc,
            style: TextStyle(
              fontSize: isSmall ? 10 : 12,
              color: isDark ? Colors.white60 : AppConstants.textDarkSecondary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
