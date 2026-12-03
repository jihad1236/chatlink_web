import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_asset_icon.dart';
import '../../../../core/widgets/download_app_dialog.dart';
import '../../../../core/widgets/login_required_dialog.dart';
import '../../../../core/widgets/optimized_image.dart';
import '../../../../domain/models/user_profile.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../providers/wallet_provider.dart';
import '../../admin/admin_dashboard_screen.dart';
import '../../auth/login_screen.dart';
import '../../auth/register_screen.dart';
import '../../profile/edit_profile_dialog.dart';
import '../../wallet/wallet_screen.dart';
import 'web_view_switcher.dart';

class WebTopNav extends StatelessWidget {
  final WebDatingView currentView;
  final ValueChanged<WebDatingView> onViewChanged;
  final bool isDark;

  const WebTopNav({
    super.key,
    required this.currentView,
    required this.onViewChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeProv = context.watch<ThemeProvider>();
    final currentUser = auth.currentUser;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isUltraNarrow = screenWidth < 360;
    final isMobile = screenWidth < 680;
    final showDesktopLinks = screenWidth >= 1080;
    final showGetAppBtn = screenWidth >= 960;
    final showSignInBtn = screenWidth >= 520;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isUltraNarrow ? 4 : (isMobile ? 8 : 24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left: Brand Logo & Title (Flexible to safely adapt on narrow viewports)
          Flexible(
            child: Image.asset(
              'assets/images/HeartLink Glossy Heart Logo.png',
              height: 80,
            ),
          ),

          const SizedBox(width: 4),

          // Desktop Nav Links
          if (showDesktopLinks)
            Flexible(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildNavHeaderButton(
                      label: 'Browse Singles',
                      icon: Icons.grid_view_rounded,
                      isActive: currentView == WebDatingView.browseGrid,
                      onTap: () => onViewChanged(WebDatingView.browseGrid),
                    ),
                    _buildNavHeaderButton(
                      label: 'Swipe Deck',
                      icon: Icons.style_rounded,
                      isActive: currentView == WebDatingView.swipeDeck,
                      onTap: () => onViewChanged(WebDatingView.swipeDeck),
                    ),
                    _buildNavHeaderButton(
                      label: 'Matches',
                      icon: Icons.favorite_rounded,
                      isActive: currentView == WebDatingView.matches,
                      onTap: () => onViewChanged(WebDatingView.matches),
                    ),
                    _buildNavHeaderButton(
                      label: 'Safety Center',
                      icon: Icons.shield_rounded,
                      assetIconPath: AppIcons.security,
                      isActive: currentView == WebDatingView.safetyCenter,
                      onTap: () => onViewChanged(WebDatingView.safetyCenter),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ),

          // Download App Button (Visible on Desktop / Large screens)
          if (showGetAppBtn) ...[
            OutlinedButton.icon(
              onPressed: () => DownloadAppDialog.show(context),
              icon: const Icon(
                Icons.install_mobile_rounded,
                size: 16,
                color: AppConstants.primaryPink,
              ),
              label: const Text(
                'Get App',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.primaryPink,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppConstants.primaryPink),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],

          // HeartLink Wallet Points Badge
          Consumer<WalletProvider>(
            builder: (context, wallet, _) {
              return InkWell(
                onTap: () {
                  if (!checkAuthOrPromptLogin(
                    context,
                    action: 'access your wallet and points',
                  )) {
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const WalletScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isUltraNarrow ? 6 : (isMobile ? 8 : 12),
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF38154D), Color(0xFF220833)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.amber.withValues(alpha: 0.7),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.amber.withValues(alpha: 0.15),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.monetization_on_rounded,
                        color: Colors.amber,
                        size: isUltraNarrow ? 13 : 15,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        isUltraNarrow
                            ? '${wallet.pointsBalance}'
                            : '${wallet.pointsBalance} Pts',
                        style: TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.w900,
                          fontSize: isUltraNarrow ? 10 : (isMobile ? 11 : 12),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 4),

          // Theme Mode Toggle
          IconButton(
            tooltip: 'Toggle Theme',
            iconSize: isUltraNarrow ? 16 : (isMobile ? 18 : 22),
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(
              minWidth: isUltraNarrow ? 22 : 28,
              minHeight: isUltraNarrow ? 22 : 28,
            ),
            icon: themeProv.isDarkMode
                ? Icon(
                    Icons.light_mode_rounded,
                    color: AppConstants.accentOrange,
                  )
                : AppAssetIcon(
                    AppIcons.moon,
                    size: isUltraNarrow ? 16 : (isMobile ? 18 : 22),
                  ),
            onPressed: themeProv.toggleTheme,
          ),
          const SizedBox(width: 4),

          // Profile / Auth Status Menu
          _buildUserAuthMenu(
            context,
            auth,
            currentUser,
            showSignInBtn: showSignInBtn,
          ),
        ],
      ),
    );
  }

  Widget _buildNavHeaderButton({
    required String label,
    required IconData icon,
    String? assetIconPath,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: TextButton.icon(
        onPressed: onTap,
        icon: assetIconPath != null
            ? AppAssetIcon(assetIconPath, size: 16)
            : Icon(
                icon,
                size: 16,
                color: isActive
                    ? AppConstants.primaryPink
                    : (isDark ? Colors.white70 : const Color(0xFF475569)),
              ),
        label: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
            color: isActive
                ? AppConstants.primaryPink
                : (isDark ? Colors.white70 : const Color(0xFF475569)),
          ),
        ),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          backgroundColor: isActive
              ? AppConstants.primaryPink.withValues(alpha: 0.12)
              : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildUserAuthMenu(
    BuildContext context,
    AuthProvider auth,
    UserProfile? currentUser, {
    bool showSignInBtn = false,
  }) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isUltraNarrow = screenWidth < 360;
    final isMobile = screenWidth < 680;
    final isTiny = screenWidth < 430;

    if (auth.isGuest || currentUser == null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showSignInBtn) ...[
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
              child: const Text(
                'Sign In',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
            const SizedBox(width: 4),
          ] else ...[
            IconButton(
              tooltip: 'Sign In',
              icon: const Icon(
                Icons.login_rounded,
                size: 18,
                color: AppConstants.primaryPink,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
            ),
            const SizedBox(width: 4),
          ],
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RegisterScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryPink,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: isUltraNarrow ? 6 : (isMobile ? 10 : 14),
                vertical: isUltraNarrow ? 4 : 6,
              ),
              minimumSize: Size(isUltraNarrow ? 40 : (isMobile ? 50 : 64), 30),
            ),
            child: Text(
              isMobile ? 'Join' : 'Join Free',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: isUltraNarrow ? 10 : (isMobile ? 11 : 12),
              ),
            ),
          ),
        ],
      );
    }

    return PopupMenuButton<String>(
      tooltip: 'Account Menu',
      onSelected: (action) {
        if (action == 'edit') {
          EditProfileDialog.show(context, currentUser);
        } else if (action == 'wallet') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const WalletScreen()),
          );
        } else if (action == 'admin') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
          );
        } else if (action == 'guest') {
          auth.loginAsGuest();
        } else if (action == 'logout') {
          auth.logout();
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              const Icon(
                Icons.edit_rounded,
                size: 18,
                color: AppConstants.primaryPink,
              ),
              const SizedBox(width: 8),
              Text('Edit Profile (${currentUser.name})'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'wallet',
          child: Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_rounded,
                size: 18,
                color: Colors.amber,
              ),
              const SizedBox(width: 8),
              Consumer<WalletProvider>(
                builder: (_, w, _) =>
                    Text('Wallet & TopPay (${w.pointsBalance} Pts)'),
              ),
            ],
          ),
        ),
        if (auth.isAdmin)
          const PopupMenuItem(
            value: 'admin',
            child: Row(
              children: [
                Icon(
                  Icons.admin_panel_settings_rounded,
                  size: 18,
                  color: Colors.redAccent,
                ),
                SizedBox(width: 8),
                Text('Admin Security Console'),
              ],
            ),
          ),
        const PopupMenuItem(
          value: 'guest',
          child: Row(
            children: [
              Icon(
                Icons.explore_outlined,
                size: 18,
                color: Colors.orangeAccent,
              ),
              SizedBox(width: 8),
              Text('Switch to Guest Mode'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout_rounded, size: 18, color: Colors.redAccent),
              SizedBox(width: 8),
              Text('Sign Out', style: TextStyle(color: Colors.redAccent)),
            ],
          ),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF221634) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: auth.isAdmin
                ? Colors.redAccent
                : AppConstants.primaryPink.withValues(alpha: 0.4),
            width: auth.isAdmin ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipOval(
              child: OptimizedImage(
                imagePath: currentUser.imagePath,
                width: 24,
                height: 24,
                fit: BoxFit.cover,
                cacheWidth: 80,
              ),
            ),
            if (!isTiny) ...[
              const SizedBox(width: 6),
              Text(
                currentUser.name.split(' ').first,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 4),
              auth.isAdmin
                  ? const Icon(
                      Icons.admin_panel_settings,
                      size: 14,
                      color: Colors.redAccent,
                    )
                  : const AppAssetIcon(AppIcons.verify, size: 15),
            ],
          ],
        ),
      ),
    );
  }
}
