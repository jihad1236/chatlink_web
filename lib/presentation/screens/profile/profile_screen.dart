import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_asset_icon.dart';
import '../../../core/widgets/download_app_dialog.dart';
import '../../../core/widgets/optimized_image.dart';
import '../../../core/widgets/trust_badge.dart';
import '../../providers/auth_provider.dart';
import '../../providers/privacy_provider.dart';
import '../../providers/theme_provider.dart';
import '../admin/admin_dashboard_screen.dart';
import '../auth/login_screen.dart';
import '../privacy/privacy_safety_screen.dart';
import 'edit_profile_dialog.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();
    final themeProv = context.watch<ThemeProvider>();
    final privacy = context.watch<PrivacyProvider>();
    final user = auth.currentUser ?? AppConstants.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: themeProv.isDarkMode
                ? const Icon(Icons.light_mode_rounded)
                : const AppAssetIcon(AppIcons.moon, size: 22),
            tooltip: 'Toggle Theme',
            onPressed: themeProv.toggleTheme,
          ),
          IconButton(
            icon: const AppAssetIcon(AppIcons.security, size: 22),
            tooltip: 'Privacy & Safety',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PrivacySafetyScreen(showBackButton: true),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          children: [
            // Avatar & Name Card
            Center(
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: auth.isAdmin ? Colors.redAccent : AppConstants.primaryPink,
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (auth.isAdmin ? Colors.redAccent : AppConstants.primaryPink).withValues(alpha: 0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: OptimizedImage(
                        imagePath: user.imagePath,
                        fit: BoxFit.cover,
                        cacheWidth: 200,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${user.name}, ${user.age}',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '📍 ${user.location} • ${user.gender}',
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TrustBadge(
                    status: auth.isAdmin
                        ? 'ADMINISTRATOR'
                        : (auth.isGuest ? 'GUEST EXPLORER' : user.verificationStatus),
                    isPill: true,
                  ),
                  const SizedBox(height: 16),

                  // Edit Profile Button
                  ElevatedButton.icon(
                    onPressed: () => EditProfileDialog.show(context, user),
                    icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 16),
                    label: const Text('Edit Profile', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.primaryPink,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // If Admin: Quick entry to Admin Console
            if (auth.isAdmin) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.redAccent),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.admin_panel_settings_rounded, color: Colors.redAccent, size: 28),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Superuser Access Active', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          Text('Manage community users, ban bad actors, inspect SOS logs.', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminDashboardScreen()));
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                      child: const Text('Console', style: TextStyle(color: Colors.white, fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ],

            // If Guest: Prompt to Sign Up or Download App
            if (auth.isGuest) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3B1854), Color(0xFF220A35)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppConstants.primaryPink),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Unlock Full Dating Privileges', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 6),
                    const Text('Create an account or login to chat with matches, send superlikes, and enable privacy shields.', style: TextStyle(color: Colors.white70, fontSize: 13)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryPink),
                          child: const Text('Sign In', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () => DownloadAppDialog.show(context),
                          style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white70)),
                          child: const Text('📱 Get Android App', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],

            // Trust Status Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? AppConstants.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? const Color(0x22FF2A85) : const Color(0x10000000),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      AppAssetIcon(AppIcons.verify, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Verified Profile Status',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Trust Level: ${privacy.settings.trustBadgeLevel}',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: AppConstants.verifiedGold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'HeartLink uses face geometry verification to eliminate catfishes and guarantee authentic human connections.',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Bio & Tags Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? AppConstants.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? const Color(0x22FF2A85) : const Color(0x10000000),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('About Me', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(user.bio, style: const TextStyle(fontSize: 14, height: 1.4)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: user.tags.map((t) => Chip(
                      label: Text(t, style: const TextStyle(fontSize: 12)),
                      backgroundColor: AppConstants.primaryPink.withValues(alpha: 0.1),
                    )).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Download Mobile App Banner
            ListTile(
              leading: const Icon(Icons.install_mobile_rounded, color: AppConstants.onlineGreen),
              title: const Text('Download HeartLink on Google Play'),
              subtitle: const Text('Version 3.4.6 • Shivam Innovations'),
              trailing: const Icon(Icons.chevron_right_rounded),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              tileColor: isDark ? AppConstants.darkCard : Colors.white,
              onTap: () => DownloadAppDialog.show(context),
            ),
            const SizedBox(height: 10),

            // Quick Navigation options
            ListTile(
              leading: const AppAssetIcon(AppIcons.security, size: 24),
              title: const Text('Privacy & Safety Settings'),
              subtitle: const Text('Incognito mode, screenshot alerts, safe word'),
              trailing: const Icon(Icons.chevron_right_rounded),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              tileColor: isDark ? AppConstants.darkCard : Colors.white,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PrivacySafetyScreen(showBackButton: true),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              leading: themeProv.isDarkMode
                  ? const Icon(
                      Icons.light_mode,
                      color: AppConstants.accentOrange,
                    )
                  : const AppAssetIcon(AppIcons.moon, size: 24),
              title: Text('Theme: ${themeProv.isDarkMode ? "Dark Neon Mode" : "Light Blush Mode"}'),
              subtitle: const Text('Switch visual appearance anytime'),
              trailing: Switch(
                value: themeProv.isDarkMode,
                onChanged: (_) => themeProv.toggleTheme(),
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              tileColor: isDark ? AppConstants.darkCard : Colors.white,
            ),
            const SizedBox(height: 24),

            // Logout / Switch Account Button
            OutlinedButton.icon(
              onPressed: () => auth.logout(),
              icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
              label: Text(
                auth.isGuest ? 'Reset Guest Session' : 'Sign Out',
                style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.redAccent),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
