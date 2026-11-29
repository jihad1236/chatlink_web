import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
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

  const WebDatingCard({
    super.key,
    required this.profile,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final privacy = context.watch<PrivacyProvider>();
    final shouldBlur = privacy.settings.blurPhotosForNonMatches &&
        privacy.settings.showPhotos == false;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 600;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppConstants.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(isMobile ? 18 : 24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(
          color: isDark ? const Color(0x33FF2A85) : const Color(0x15FF2A85),
          width: 1.2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          OptimizedImage(
            imagePath: profile.imagePath,
            fit: BoxFit.cover,
            isBlurred: shouldBlur,
            cacheWidth: 600,
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.1),
                    Colors.black.withValues(alpha: 0.8),
                    Colors.black.withValues(alpha: 0.95),
                  ],
                  stops: const [0.35, 0.55, 0.8, 1.0],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          Positioned(
            top: isMobile ? 8 : 14,
            left: isMobile ? 8 : 14,
            child: TrustBadge(status: profile.verificationStatus, isPill: true),
          ),
          if (profile.isOnline)
            Positioned(
              top: isMobile ? 8 : 14,
              right: isMobile ? 8 : 14,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: isMobile ? 6 : 8, vertical: isMobile ? 3 : 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.fiber_manual_record, size: 8, color: AppConstants.onlineGreen),
                    const SizedBox(width: 3),
                    Text(
                      'Online',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isMobile ? 9 : 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            left: isMobile ? 10 : 16,
            right: isMobile ? 10 : 16,
            bottom: isMobile ? 10 : 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${profile.name}, ${profile.age}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 15 : 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.location_on, size: isMobile ? 11 : 13, color: Colors.white70),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        '${profile.location} • ${profile.distance}',
                        style: TextStyle(color: Colors.white70, fontSize: isMobile ? 10 : 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isMobile ? 3 : 6),
                Text(
                  profile.bio,
                  style: TextStyle(color: Colors.white, fontSize: isMobile ? 10 : 12, height: 1.2),
                  maxLines: isMobile ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: isMobile ? 4 : 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: profile.tags.take(isMobile ? 1 : 3).map((tag) {
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: isMobile ? 6 : 8, vertical: isMobile ? 2 : 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isMobile ? 9 : 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }).toList(growable: false),
                ),
                SizedBox(height: isMobile ? 6 : 12),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: isMobile ? 30 : 38,
                        decoration: BoxDecoration(
                          gradient: AppConstants.primaryGradient,
                          borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
                        ),
                        child: ElevatedButton.icon(
                          onPressed: () {
                            if (!checkAuthOrPromptLogin(context, action: 'like and connect with ${profile.name}')) return;
                            context.read<DiscoveryProvider>().swipeLike();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Liked ${profile.name}! Added to your Connections.'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          icon: Icon(Icons.favorite, color: Colors.white, size: isMobile ? 12 : 16),
                          label: Text(
                            isMobile ? 'Like' : 'Connect',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: isMobile ? 10 : 12,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    // Voice Call (100 Pts / min)
                    Container(
                      width: isMobile ? 30 : 36,
                      height: isMobile ? 30 : 36,
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
                        border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.5)),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.call_rounded, color: Colors.greenAccent, size: isMobile ? 13 : 17),
                        padding: EdgeInsets.zero,
                        tooltip: 'Voice Call (100 Pts/min)',
                        onPressed: () {
                          if (!checkAuthOrPromptLogin(context, action: 'make voice calls')) return;
                          final wallet = context.read<WalletProvider>();
                          if (!wallet.canMakeCall) {
                            InsufficientPointsDialog.show(context, featureName: 'Voice Call');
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
                    ),
                    const SizedBox(width: 5),
                    // Video Call (100 Pts / min)
                    Container(
                      width: isMobile ? 30 : 36,
                      height: isMobile ? 30 : 36,
                      decoration: BoxDecoration(
                        color: Colors.blueAccent.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
                        border: Border.all(color: Colors.lightBlueAccent.withValues(alpha: 0.5)),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.videocam_rounded, color: Colors.lightBlueAccent, size: isMobile ? 13 : 17),
                        padding: EdgeInsets.zero,
                        tooltip: 'Video Call (100 Pts/min)',
                        onPressed: () {
                          if (!checkAuthOrPromptLogin(context, action: 'make video calls')) return;
                          final wallet = context.read<WalletProvider>();
                          if (!wallet.canMakeCall) {
                            InsufficientPointsDialog.show(context, featureName: 'Video Call');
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
                    ),
                    const SizedBox(width: 5),
                    Container(
                      width: isMobile ? 30 : 36,
                      height: isMobile ? 30 : 36,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.chat_bubble_outline_rounded, color: Colors.white, size: isMobile ? 13 : 17),
                        padding: EdgeInsets.zero,
                        tooltip: 'Direct Chat',
                        onPressed: () {
                          if (!checkAuthOrPromptLogin(context, action: 'send direct messages to ${profile.name}')) return;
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
}
