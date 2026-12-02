import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_asset_icon.dart';
import '../../../../core/widgets/login_required_dialog.dart';
import '../../../../core/widgets/optimized_image.dart';
import '../../../../core/widgets/trust_badge.dart';
import '../../../../domain/models/user_profile.dart';
import '../../../providers/discovery_provider.dart';
import '../../../providers/privacy_provider.dart';
import '../../../providers/wallet_provider.dart';
import '../../call/video_call_screen.dart';
import '../../call/voice_call_screen.dart';
import '../../chat/chat_detail_screen.dart';
import '../../wallet/insufficient_points_dialog.dart';

class WebDatingCard extends StatelessWidget {
  final UserProfile profile;
  final bool isDark;

  const WebDatingCard({super.key, required this.profile, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final privacy = context.watch<PrivacyProvider>();
    final shouldBlur =
        privacy.settings.blurPhotosForNonMatches &&
        privacy.settings.showPhotos == false;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 600;
    final radius = isMobile ? 20.0 : 24.0;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppConstants.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.42 : 0.12),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: AppConstants.primaryPink.withValues(
              alpha: isDark ? 0.12 : 0.06,
            ),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.12)
              : AppConstants.primaryPink.withValues(alpha: 0.14),
          width: 1.2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Profile Portrait
          OptimizedImage(
            imagePath: profile.imagePath,
            fit: BoxFit.cover,
            isBlurred: shouldBlur,
            cacheWidth: 600,
          ),

          // Subtle top vignette for badge readability + deep bottom gradient for info contrast
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.28),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.18),
                    Colors.black.withValues(alpha: 0.82),
                    Colors.black.withValues(alpha: 0.96),
                  ],
                  stops: const [0.0, 0.22, 0.48, 0.78, 1.0],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // Top Left Trust Badge
          Positioned(
            top: isMobile ? 10 : 14,
            left: isMobile ? 10 : 14,
            child: TrustBadge(status: profile.verificationStatus, isPill: true),
          ),

          // Top Right Online Status Pill
          if (profile.isOnline)
            Positioned(
              top: isMobile ? 10 : 14,
              right: isMobile ? 10 : 14,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 7 : 10,
                  vertical: isMobile ? 3.5 : 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.58),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppConstants.onlineGreen.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: AppConstants.onlineGreen,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppConstants.onlineGreen.withValues(
                              alpha: 0.7,
                            ),
                            blurRadius: 5,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Online',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isMobile ? 9.5 : 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Bottom Profile Info & Action Controls
          Positioned(
            left: isMobile ? 12 : 16,
            right: isMobile ? 12 : 16,
            bottom: isMobile ? 12 : 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Name, Age & Verified Icon
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${profile.name}, ${profile.age}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 16 : 21,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                          shadows: const [
                            Shadow(color: Colors.black54, blurRadius: 8),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    AppAssetIcon(AppIcons.verify, size: isMobile ? 16 : 19),
                  ],
                ),
                const SizedBox(height: 3),

                // Location & Distance
                Row(
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      size: isMobile ? 12 : 14,
                      color: AppConstants.primaryPink,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${profile.location} • ${profile.distance}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: isMobile ? 10.5 : 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isMobile ? 4 : 7),

                // Bio
                Text(
                  profile.bio,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: isMobile ? 10.5 : 12.5,
                    height: 1.3,
                  ),
                  maxLines: isMobile ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: isMobile ? 6 : 9),

                // Interest Tags
                Wrap(
                  spacing: 5,
                  runSpacing: 4,
                  children: profile.tags
                      .take(isMobile ? 2 : 3)
                      .map((tag) {
                        return Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 7 : 9,
                            vertical: isMobile ? 2.5 : 3.5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.24),
                            ),
                          ),
                          child: Text(
                            tag,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isMobile ? 9.5 : 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      })
                      .toList(growable: false),
                ),
                SizedBox(height: isMobile ? 8 : 13),

                // Action Bar
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: isMobile ? 34 : 40,
                        decoration: BoxDecoration(
                          gradient: AppConstants.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppConstants.primaryPink.withValues(
                                alpha: 0.4,
                              ),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          onPressed: () {
                            if (!checkAuthOrPromptLogin(
                              context,
                              action: 'like and connect with ${profile.name}',
                            )) {
                              return;
                            }
                            context.read<DiscoveryProvider>().swipeLike();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Liked ${profile.name}! Added to your Connections.',
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          icon: Icon(
                            Icons.favorite_rounded,
                            color: Colors.white,
                            size: isMobile ? 13 : 16,
                          ),
                          label: Text(
                            isMobile ? 'Like' : 'Connect',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: isMobile ? 11 : 13,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Voice Call (100 Pts / min)
                    _buildQuickActionIcon(
                      size: isMobile ? 34 : 40,
                      iconSize: isMobile ? 18 : 22,
                      assetIconPath: AppIcons.telephoneCall,
                      bgColor: const Color(0xFF10B981).withValues(alpha: 0.22),
                      borderColor: const Color(0xFF34D399)
                          .withValues(alpha: 0.45),
                      tooltip: 'Voice Call (100 Pts/min)',
                      onPressed: () {
                        if (!checkAuthOrPromptLogin(
                          context,
                          action: 'make voice calls',
                        )) {
                          return;
                        }
                        final wallet = context.read<WalletProvider>();
                        if (!wallet.canMakeCall) {
                          InsufficientPointsDialog.show(
                            context,
                            featureName: 'Voice Call',
                          );
                          return;
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => VoiceCallScreen(
                              userId: profile.id,
                              userName: profile.name,
                              userAvatar: profile.imagePath,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 6),
                    // Video Call (100 Pts / min)
                    _buildQuickActionIcon(
                      size: isMobile ? 34 : 40,
                      iconSize: isMobile ? 18 : 22,
                      assetIconPath: AppIcons.videoCalling,
                      bgColor: const Color(0xFF3B82F6).withValues(alpha: 0.22),
                      borderColor: const Color(0xFF60A5FA)
                          .withValues(alpha: 0.45),
                      tooltip: 'Video Call (100 Pts/min)',
                      onPressed: () {
                        if (!checkAuthOrPromptLogin(
                          context,
                          action: 'make video calls',
                        )) {
                          return;
                        }
                        final wallet = context.read<WalletProvider>();
                        if (!wallet.canMakeCall) {
                          InsufficientPointsDialog.show(
                            context,
                            featureName: 'Video Call',
                          );
                          return;
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => VideoCallScreen(
                              userId: profile.id,
                              userName: profile.name,
                              userAvatar: profile.imagePath,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 6),
                    // Direct Chat
                    _buildQuickActionIcon(
                      size: isMobile ? 34 : 40,
                      iconSize: isMobile ? 18 : 22,
                      assetIconPath: AppIcons.chat,
                      bgColor: Colors.white.withValues(alpha: 0.16),
                      borderColor: Colors.white.withValues(alpha: 0.3),
                      tooltip: 'Direct Chat',
                      onPressed: () {
                        if (!checkAuthOrPromptLogin(
                          context,
                          action: 'send direct messages to ${profile.name}',
                        )) {
                          return;
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatDetailScreen(
                              userId: profile.id,
                              userName: profile.name,
                              userAvatar: profile.imagePath,
                              isOnline: profile.isOnline,
                              verificationStatus: profile.verificationStatus,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionIcon({
    required double size,
    required double iconSize,
    required String assetIconPath,
    required Color bgColor,
    required Color borderColor,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: IconButton(
        icon: AppAssetIcon(assetIconPath, size: iconSize),
        padding: EdgeInsets.zero,
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }
}
