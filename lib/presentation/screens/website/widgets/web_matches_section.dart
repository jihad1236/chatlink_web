import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/login_required_dialog.dart';
import '../../../../core/widgets/optimized_image.dart';
import '../../../../domain/models/match_item.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/connections_provider.dart';
import '../../auth/login_screen.dart';
import '../../chat/chat_detail_screen.dart';

class WebMatchesSection extends StatelessWidget {
  final bool isDark;

  const WebMatchesSection({
    super.key,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final connections = context.watch<ConnectionsProvider>();
    final auth = context.watch<AuthProvider>();
    final matches = connections.matches;
    final isMobile = MediaQuery.sizeOf(context).width < 600;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Connections',
              style: TextStyle(
                fontSize: isMobile ? 24 : 32,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Your matches and active users',
              style: TextStyle(
                fontSize: isMobile ? 13 : 16,
                color: isDark ? Colors.white60 : const Color(0xFF475569),
              ),
            ),
            if (auth.isGuest) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF28133C) : const Color(0xFFFFF0F5),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppConstants.primaryPink.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lock_person_rounded, color: AppConstants.primaryPink, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Guest Mode: You can view matches, but must sign in to start chatting.',
                        style: TextStyle(
                          fontSize: isMobile ? 11 : 13,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : AppConstants.textDarkPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.primaryPink,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Sign In', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            ...matches.map((m) => WebConnectionCard(match: m, isDark: isDark)),
          ],
        ),
      ),
    );
  }
}

class WebConnectionCard extends StatelessWidget {
  final MatchItem match;
  final bool isDark;

  const WebConnectionCard({
    super.key,
    required this.match,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 600;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppConstants.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isDark ? const Color(0x22FF2A85) : const Color(0x10000000),
        ),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20, vertical: isMobile ? 6 : 10),
        leading: Stack(
          children: [
            ClipOval(
              child: OptimizedImage(
                imagePath: match.user.imagePath,
                width: isMobile ? 46 : 56,
                height: isMobile ? 46 : 56,
                fit: BoxFit.cover,
                cacheWidth: 150,
              ),
            ),
            if (match.user.isOnline)
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppConstants.onlineGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
          ],
        ),
        title: Text(
          match.user.name,
          style: TextStyle(fontSize: isMobile ? 15 : 18, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          match.lastMessage,
          style: TextStyle(
            fontSize: isMobile ? 12 : 14,
            color: isDark ? Colors.white60 : const Color(0xFF64748B),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: ElevatedButton(
          onPressed: () {
            if (!checkAuthOrPromptLogin(context, action: 'chat with matches')) return;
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
          style: ElevatedButton.styleFrom(
            backgroundColor: AppConstants.primaryPink,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 10 : 16, vertical: isMobile ? 6 : 10),
          ),
          child: Text(
            isMobile ? 'Chat' : 'Open Chat',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: isMobile ? 12 : 14),
          ),
        ),
      ),
    );
  }
}
