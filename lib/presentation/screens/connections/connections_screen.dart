import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/optimized_image.dart';
import '../../../domain/models/match_item.dart';
import '../../../domain/models/user_profile.dart';
import '../../providers/connections_provider.dart';
import '../chat/chat_detail_screen.dart';

class ConnectionsScreen extends StatelessWidget {
  const ConnectionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Consumer<ConnectionsProvider>(
          builder: (context, provider, _) {
            final matches = provider.matches;
            final activeUsers = provider.activeUsers;
            final selectedTab = provider.selectedTab;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Area
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Connections',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Your matches and active users',
                        style: TextStyle(
                          fontSize: 16,
                          color: isDark ? Colors.white60 : const Color(0xFF475569),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Tabs: My Matches (2) & Active Users (0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      // Matches Pill
                      _buildTabPill(
                        label: 'My Matches (${provider.matchesCount})',
                        icon: Icons.favorite_border_rounded,
                        isSelected: selectedTab == ConnectionsTab.matches,
                        onTap: () => provider.setSelectedTab(ConnectionsTab.matches),
                      ),
                      const SizedBox(width: 12),
                      // Active Users Pill
                      _buildTabPill(
                        label: 'Active Users (${provider.activeUsersCount})',
                        icon: Icons.bolt_rounded,
                        isSelected: selectedTab == ConnectionsTab.activeUsers,
                        onTap: () => provider.setSelectedTab(ConnectionsTab.activeUsers),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Content List
                Expanded(
                  child: provider.isLoading
                      ? const Center(child: CircularProgressIndicator(color: AppConstants.primaryPink))
                      : selectedTab == ConnectionsTab.matches
                          ? _buildMatchesList(context, matches, isDark)
                          : _buildActiveUsersList(context, activeUsers, isDark),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTabPill({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    if (isSelected) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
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
              Icon(icon, size: 18, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: const Color(0xFF334155)),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF334155),
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchesList(BuildContext context, List<MatchItem> matches, bool isDark) {
    if (matches.isEmpty) {
      return const Center(
        child: Text(
          'No matches yet. Go to Discover to find someone!',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      itemCount: matches.length,
      itemBuilder: (context, index) {
        final match = matches[index];
        return RepaintBoundary(
          child: _buildMatchCard(context, match, isDark),
        );
      },
    );
  }

  Widget _buildMatchCard(BuildContext context, MatchItem match, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isDark ? AppConstants.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isDark ? const Color(0x22FF2A85) : const Color(0x10000000),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatDetailScreen(
                  userId: match.user.id,
                  userName: match.user.name,
                  userAvatar: match.user.imagePath,
                  isOnline: match.user.isOnline,
                  verificationStatus: match.user.verificationStatus,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                // Circular Avatar
                Stack(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: OptimizedImage(
                        imagePath: match.user.imagePath,
                        fit: BoxFit.cover,
                        cacheWidth: 150,
                      ),
                    ),
                    if (match.user.isOnline)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: AppConstants.onlineGreen,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDark ? AppConstants.darkCard : Colors.white,
                              width: 2.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 16),

                // Name & Subtitle (Swipe to meet your match!)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        match.user.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        match.lastMessage,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white60 : const Color(0xFF64748B),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),

                // Chevron icon
                Icon(
                  Icons.chevron_right_rounded,
                  color: isDark ? Colors.white38 : const Color(0xFFCBD5E1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveUsersList(BuildContext context, List<UserProfile> users, bool isDark) {
    if (users.isEmpty) {
      return const Center(
        child: Text(
          'No active users online at the moment.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return RepaintBoundary(
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? AppConstants.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? const Color(0x22FF2A85) : const Color(0x10000000),
              ),
            ),
            child: Row(
              children: [
                Stack(
                  children: [
                    ClipOval(
                      child: OptimizedImage(
                        imagePath: user.imagePath,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        cacheWidth: 120,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          color: AppConstants.onlineGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${user.name}, ${user.age}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        'Active now in ${user.location}',
                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatDetailScreen(
                          userId: user.id,
                          userName: user.name,
                          userAvatar: user.imagePath,
                          isOnline: user.isOnline,
                          verificationStatus: user.verificationStatus,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryPink,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Chat', style: TextStyle(color: Colors.white, fontSize: 13)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
