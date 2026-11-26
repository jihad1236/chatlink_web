import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/optimized_image.dart';
import '../../../core/widgets/trust_badge.dart';
import '../../../domain/models/user_profile.dart';
import '../../providers/discovery_provider.dart';
import '../../providers/privacy_provider.dart';
import '../chat/chat_detail_screen.dart';

class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen>
    with SingleTickerProviderStateMixin {
  double _cardOffsetX = 0;
  double _cardOffsetY = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppConstants.primaryGradient,
              ),
              child: const Icon(Icons.favorite, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 8),
            Text(
              AppConstants.appName,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 22,
                color: isDark ? Colors.white : AppConstants.textDarkPrimary,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Filter Preferences',
            onPressed: () => _showFilterDialog(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Consumer<DiscoveryProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppConstants.primaryPink,
                ),
              );
            }

            // Check if match occurred
            if (provider.lastMatchedProfile != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                final match = provider.lastMatchedProfile;
                if (match != null) {
                  provider.clearMatchDialog();
                  _showMatchDialog(context, match);
                }
              });
            }

            final currentProfile = provider.currentProfile;

            if (currentProfile == null) {
              return _buildEmptyState(context, provider);
            }

            return Column(
              children: [
                // Swiping Card Area
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: GestureDetector(
                      onPanUpdate: (details) {
                        setState(() {
                          _cardOffsetX += details.delta.dx;
                          _cardOffsetY += details.delta.dy;
                        });
                      },
                      onPanEnd: (details) {
                        if (_cardOffsetX > 100) {
                          provider.swipeLike();
                        } else if (_cardOffsetX < -100) {
                          provider.swipePass();
                        }
                        setState(() {
                          _cardOffsetX = 0;
                          _cardOffsetY = 0;
                        });
                      },
                      child: RepaintBoundary(
                        child: Transform.translate(
                          offset: Offset(_cardOffsetX, _cardOffsetY),
                          child: Transform.rotate(
                            angle: _cardOffsetX * 0.0008,
                            child: _buildProfileCard(
                              context,
                              currentProfile,
                              isDark,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Action Buttons Bar
                _buildActionButtons(context, provider),
                const SizedBox(height: 12),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildProfileCard(
    BuildContext context,
    UserProfile profile,
    bool isDark,
  ) {
    final privacy = context.watch<PrivacyProvider>();
    final shouldBlur =
        privacy.settings.blurPhotosForNonMatches &&
        privacy.settings.showPhotos == false;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppConstants.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: isDark ? const Color(0x33FF2A85) : const Color(0x15FF2A85),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Photo Background
          OptimizedImage(
            imagePath: profile.imagePath,
            fit: BoxFit.cover,
            isBlurred: shouldBlur,
            cacheWidth: 800,
          ),

          // Gradient overlay for text legibility
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.15),
                    Colors.black.withValues(alpha: 0.85),
                    Colors.black.withValues(alpha: 0.95),
                  ],
                  stops: const [0.3, 0.5, 0.75, 1.0],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // Profile Content Overlay
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Name & Age & Online Dot
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${profile.name} ${profile.age}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (profile.isOnline) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppConstants.onlineGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),

                // Trust Badge Level (e.g. Moderate • Verified)
                TrustBadge(status: profile.verificationStatus, isPill: true),
                const SizedBox(height: 8),

                // Location
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: Colors.white70,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${profile.location} • ${profile.distance}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Bio
                Text(
                  profile.bio,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.35,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),

                // Interest Tags
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: profile.tags
                      .map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white30, width: 1),
                          ),
                          child: Text(
                            tag,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      })
                      .toList(growable: false),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, DiscoveryProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Rewind (Yellow)
          _buildCircleButton(
            icon: Icons.replay_rounded,
            color: const Color(0xFFFFB300),
            size: 48,
            onPressed: provider.canRewind ? provider.rewind : null,
          ),

          // Pass / Dislike (Pink / Red)
          _buildCircleButton(
            icon: Icons.close_rounded,
            color: const Color(0xFFFF3366),
            size: 58,
            onPressed: provider.swipePass,
          ),

          // Super Like (Blue)
          _buildCircleButton(
            icon: Icons.star_rounded,
            color: const Color(0xFF2979FF),
            size: 50,
            onPressed: provider.swipeSuperLike,
          ),

          // Like / Heart (Green)
          _buildCircleButton(
            icon: Icons.favorite_rounded,
            color: const Color(0xFF00E676),
            size: 58,
            onPressed: provider.swipeLike,
          ),
        ],
      ),
    );
  }

  Widget _buildCircleButton({
    required IconData icon,
    required Color color,
    required double size,
    required VoidCallback? onPressed,
  }) {
    final isEnabled = onPressed != null;
    return RepaintBoundary(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: isEnabled ? 0.16 : 0.05),
          border: Border.all(
            color: isEnabled ? color : Colors.grey.withValues(alpha: 0.3),
            width: 1.8,
          ),
        ),
        child: IconButton(
          icon: Icon(icon, color: isEnabled ? color : Colors.grey),
          onPressed: onPressed,
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, DiscoveryProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppConstants.primaryPink.withValues(alpha: 0.15),
            ),
            child: const Icon(
              Icons.favorite_border_rounded,
              size: 56,
              color: AppConstants.primaryPink,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'You\'ve explored all profiles for now!',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Check back soon or reset to review profiles again.',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: provider.reset,
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            label: const Text(
              'Start Over',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryPink,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMatchDialog(BuildContext context, UserProfile profile) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF26103D), Color(0xFF140724)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppConstants.primaryPink, width: 2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.favorite_rounded,
                  color: AppConstants.primaryPink,
                  size: 54,
                ),
                const SizedBox(height: 12),
                const Text(
                  'It\'s a Match!',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You and ${profile.name} liked each other.\nA safe space to chat is now ready!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ClipOval(
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 16),
                    ClipOval(
                      child: Image.asset(
                        profile.imagePath,
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: AppConstants.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Send Message',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Keep Swiping',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFilterDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Discovery Filters',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                'Age Range: 18 - 30',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              RangeSlider(
                values: const RangeValues(20, 28),
                min: 18,
                max: 50,
                activeColor: AppConstants.primaryPink,
                onChanged: (_) {},
              ),
              const SizedBox(height: 12),
              const Text(
                'Maximum Distance: 25 km',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Slider(
                value: 25,
                min: 1,
                max: 100,
                activeColor: AppConstants.primaryPink,
                onChanged: (_) {},
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryPink,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Apply Filters',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
