import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/custom_toggle_tile.dart';
import '../../../core/widgets/download_app_dialog.dart';
import '../../../core/widgets/optimized_image.dart';
import '../../../core/widgets/trust_badge.dart';
import '../../../domain/models/match_item.dart';
import '../../../domain/models/user_profile.dart';
import '../../providers/auth_provider.dart';
import '../../providers/connections_provider.dart';
import '../../providers/discovery_provider.dart';
import '../../providers/privacy_provider.dart';
import '../../providers/theme_provider.dart';
import '../admin/admin_dashboard_screen.dart';
import '../auth/login_screen.dart';
import '../auth/register_screen.dart';
import '../chat/chat_detail_screen.dart';
import '../profile/edit_profile_dialog.dart';

enum WebDatingView { browseGrid, swipeDeck, matches, safetyCenter }

class DatingWebsiteScreen extends StatefulWidget {
  const DatingWebsiteScreen({super.key});

  @override
  State<DatingWebsiteScreen> createState() => _DatingWebsiteScreenState();
}

class _DatingWebsiteScreenState extends State<DatingWebsiteScreen> {
  WebDatingView _currentView = WebDatingView.browseGrid;

  // Search Bar Filter State
  String _selectedMyGender = 'Man';
  String _selectedSeekingGender = 'Woman';
  String _selectedLocation = 'All Cities';
  String _selectedAgeBracket = 'All Ages';
  String _searchKeyword = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DownloadAppDialog.triggerLaunchPopupIfGuest(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: isDark ? AppConstants.darkBackground : AppConstants.lightBackground,
      body: CustomScrollView(
        slivers: [
          // 1. Sticky Notification Banner for Guest / Admin switch
          SliverToBoxAdapter(
            child: _buildRoleNoticeBanner(context, auth, isDark),
          ),

          // 2. Dating.com Style Sticky Navigation Header
          SliverAppBar(
            pinned: true,
            elevation: 2,
            backgroundColor: isDark ? const Color(0xFF140B1F) : Colors.white,
            titleSpacing: 24,
            toolbarHeight: 70,
            title: _buildTopNav(context, auth, isDark),
            automaticallyImplyLeading: false,
          ),

          // 3. High-Impact Dating.com Hero & Quick Matcher
          SliverToBoxAdapter(
            child: _buildHeroSection(context, isDark),
          ),

          // 4. View Switcher Tabs (Browse Singles, Swipe Deck, Matches, Privacy Center)
          SliverToBoxAdapter(
            child: _buildViewSwitcher(context, isDark),
          ),

          // 5. Main Body Content based on active view
          SliverPadding(
            padding: EdgeInsets.symmetric(
              horizontal: MediaQuery.sizeOf(context).width < 600 ? 12 : 24,
              vertical: 16,
            ),
            sliver: _buildMainContentSliver(context, isDark),
          ),

          // 6. Eight Key Safety Features Showcase (Image 1)
          SliverToBoxAdapter(
            child: _buildSafetyFeaturesSection(context, isDark),
          ),

          // 7. Play Store About & Device Compatibility Section
          SliverToBoxAdapter(
            child: _buildPlayStoreAboutSection(context, isDark),
          ),

          // 8. Footer Section
          SliverToBoxAdapter(
            child: _buildFooterSection(context, isDark),
          ),
        ],
      ),
    );
  }

  // --- Role Notice Banner (Guest, User, Admin) ---
  Widget _buildRoleNoticeBanner(BuildContext context, AuthProvider auth, bool isDark) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 700;

    if (auth.isAdmin) {
      return Container(
        color: Colors.redAccent.withValues(alpha: 0.15),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: isMobile
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.admin_panel_settings_rounded, size: 18, color: Colors.redAccent),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Admin Mode: Shivam Innovations Superuser Console',
                          style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Open Admin Console', style: TextStyle(color: Colors.white, fontSize: 12)),
                  ),
                ],
              )
            : Row(
                children: [
                  const Icon(Icons.admin_panel_settings_rounded, size: 18, color: Colors.redAccent),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Admin Mode Active: Shivam Innovations Superuser Security Console enabled.',
                      style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Open Admin Console', style: TextStyle(color: Colors.white, fontSize: 12)),
                  ),
                ],
              ),
      );
    }

    if (auth.isGuest) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF38154D), Color(0xFF210931)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: isMobile
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.explore_rounded, size: 18, color: AppConstants.accentOrange),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '👋 Welcome to HeartLink! Browsing in Guest Mode.',
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      OutlinedButton(
                        onPressed: () => DownloadAppDialog.show(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppConstants.primaryPink),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('📱 Download App', style: TextStyle(color: AppConstants.primaryPink, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.primaryPink,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Join Free', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                        child: const Text('Sign In', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              )
            : Row(
                children: [
                  const Icon(Icons.explore_rounded, size: 18, color: AppConstants.accentOrange),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      '👋 Welcome to HeartLink! You are browsing in Guest Mode. Experience verified dating online or download our mobile app.',
                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () => DownloadAppDialog.show(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppConstants.primaryPink),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('📱 Download App', style: TextStyle(color: AppConstants.primaryPink, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.primaryPink,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Join Free', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                        child: const Text('Sign In', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
      );
    }

    return const SizedBox.shrink();
  }

  // --- Top Navigation Bar ---
  Widget _buildTopNav(BuildContext context, AuthProvider auth, bool isDark) {
    final themeProv = context.watch<ThemeProvider>();
    final connections = context.watch<ConnectionsProvider>();
    final currentUser = auth.currentUser;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isTiny = screenWidth < 430;

    return Row(
      children: [
        // Brand Logo & Title
        Container(
          width: isTiny ? 32 : 38,
          height: isTiny ? 32 : 38,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppConstants.primaryGradient,
          ),
          child: Icon(Icons.favorite, color: Colors.white, size: isTiny ? 18 : 22),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppConstants.appName,
              style: TextStyle(
                fontSize: isTiny ? 18 : 22,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : AppConstants.textDarkPrimary,
                letterSpacing: -0.5,
              ),
            ),
            if (!isTiny)
              const Text(
                AppConstants.appTagline,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  color: AppConstants.primaryPink,
                ),
              ),
          ],
        ),

        const Spacer(),

        // Desktop Nav Links
        if (screenWidth > 900)
          Flexible(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildNavHeaderButton(
                    label: 'Browse Singles',
                    icon: Icons.grid_view_rounded,
                    isActive: _currentView == WebDatingView.browseGrid,
                    onTap: () => setState(() => _currentView = WebDatingView.browseGrid),
                    isDark: isDark,
                  ),
                  _buildNavHeaderButton(
                    label: 'Swipe Deck',
                    icon: Icons.style_rounded,
                    isActive: _currentView == WebDatingView.swipeDeck,
                    onTap: () => setState(() => _currentView = WebDatingView.swipeDeck),
                    isDark: isDark,
                  ),
                  _buildNavHeaderButton(
                    label: 'Matches (${connections.matchesCount})',
                    icon: Icons.favorite_rounded,
                    isActive: _currentView == WebDatingView.matches,
                    onTap: () => setState(() => _currentView = WebDatingView.matches),
                    isDark: isDark,
                  ),
                  _buildNavHeaderButton(
                    label: 'Privacy & Safety',
                    icon: Icons.shield_rounded,
                    isActive: _currentView == WebDatingView.safetyCenter,
                    onTap: () => setState(() => _currentView = WebDatingView.safetyCenter),
                    isDark: isDark,
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),

        // Download App Pill
        if (!isTiny)
          OutlinedButton.icon(
            onPressed: () => DownloadAppDialog.show(context),
            icon: const Icon(Icons.install_mobile_rounded, size: 16, color: AppConstants.primaryPink),
            label: const Text(
              'Get App',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppConstants.primaryPink),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppConstants.primaryPink),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            ),
          ),
        if (!isTiny) const SizedBox(width: 6),

        // Theme Mode Toggle
        IconButton(
          tooltip: 'Toggle Theme',
          iconSize: isTiny ? 20 : 24,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          icon: Icon(
            themeProv.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            color: AppConstants.accentOrange,
          ),
          onPressed: themeProv.toggleTheme,
        ),
        const SizedBox(width: 6),

        // Profile / Auth Status Menu
        _buildUserAuthMenu(context, auth, currentUser, isDark),
      ],
    );
  }

  Widget _buildUserAuthMenu(BuildContext context, AuthProvider auth, UserProfile? currentUser, bool isDark) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isTiny = screenWidth < 430;

    if (auth.isGuest || currentUser == null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isTiny)
            TextButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
              },
              child: const Text('Sign In', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryPink,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: EdgeInsets.symmetric(horizontal: isTiny ? 10 : 14, vertical: 8),
            ),
            child: Text(isTiny ? 'Join' : 'Join Free', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          ),
        ],
      );
    }

    return PopupMenuButton<String>(
      tooltip: 'Account Menu',
      onSelected: (action) {
        if (action == 'edit') {
          EditProfileDialog.show(context, currentUser);
        } else if (action == 'admin') {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminDashboardScreen()));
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
              const Icon(Icons.edit_rounded, size: 18, color: AppConstants.primaryPink),
              const SizedBox(width: 8),
              Text('Edit Profile (${currentUser.name})'),
            ],
          ),
        ),
        if (!auth.isAdmin)
        if (auth.isAdmin)
          const PopupMenuItem(
            value: 'admin',
            child: Row(
              children: [
                Icon(Icons.admin_panel_settings_rounded, size: 18, color: Colors.purpleAccent),
                Icon(Icons.admin_panel_settings_rounded, size: 18, color: Colors.redAccent),
                SizedBox(width: 8),
                Text('Switch to Admin Portal'),
                Text('Admin Security Console'),
              ],
            ),
          ),
        const PopupMenuItem(
          value: 'guest',
          child: Row(
            children: [
              Icon(Icons.explore_outlined, size: 18, color: Colors.orangeAccent),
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF221634) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: auth.isAdmin ? Colors.redAccent : AppConstants.primaryPink.withValues(alpha: 0.4),
            width: auth.isAdmin ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipOval(
              child: OptimizedImage(
                imagePath: currentUser.imagePath,
                width: 26,
                height: 26,
                fit: BoxFit.cover,
                cacheWidth: 80,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              currentUser.name.split(' ').first,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 6),
            Icon(
              auth.isAdmin ? Icons.admin_panel_settings : Icons.verified_rounded,
              size: 16,
              color: auth.isAdmin ? Colors.redAccent : AppConstants.verifiedGold,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavHeaderButton({
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: isActive
            ? BoxDecoration(
                color: AppConstants.primaryPink.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppConstants.primaryPink, width: 1.2),
              )
            : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isActive ? AppConstants.primaryPink : (isDark ? Colors.white70 : Colors.black87),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                color: isActive ? AppConstants.primaryPink : (isDark ? Colors.white70 : Colors.black87),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Hero Section & Quick Match Finder Bar ---
  Widget _buildHeroSection(BuildContext context, bool isDark) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 680;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: isDark
            ? const LinearGradient(
                colors: [Color(0xFF240E34), Color(0xFF140822), Color(0xFF0D0614)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              )
            : const LinearGradient(
                colors: [Color(0xFFFFF0F5), Color(0xFFFFFAFC), Color(0xFFFFFFFF)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0x22FF2A85) : const Color(0x15FF2A85),
          ),
        ),
      ),
      padding: EdgeInsets.fromLTRB(isMobile ? 16 : 24, isMobile ? 24 : 36, isMobile ? 16 : 24, isMobile ? 28 : 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              // Badge
              Container(
                padding: EdgeInsets.symmetric(horizontal: isMobile ? 10 : 14, vertical: 5),
                decoration: BoxDecoration(
                  color: AppConstants.primaryPink.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppConstants.primaryPink.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.shield_rounded, size: 14, color: AppConstants.primaryPink),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        isMobile
                            ? 'VERIFIED & SCREENSHOT PROTECTED'
                            : '100% VERIFIED PROFILES • SCREENSHOT PROTECTED',
                        style: TextStyle(
                          color: AppConstants.primaryPink,
                          fontWeight: FontWeight.bold,
                          fontSize: isMobile ? 10 : 11,
                          letterSpacing: isMobile ? 0.5 : 1.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Title Headline
              Text(
                'More Than Dating',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isMobile ? 28 : (screenWidth > 900 ? 46 : 36),
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                  color: isDark ? Colors.white : AppConstants.textDarkPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'A Safe & Private Space to Connect With Real Verified Singles',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isMobile ? 14 : 17,
                  color: isDark ? Colors.white70 : AppConstants.textDarkSecondary,
                ),
              ),
              const SizedBox(height: 24),

              // Quick Match Finder Bar
              Container(
                padding: EdgeInsets.all(isMobile ? 16 : 20),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1B1127) : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppConstants.primaryPink.withValues(alpha: isDark ? 0.2 : 0.1),
                      blurRadius: 28,
                      offset: const Offset(0, 10),
                    ),
                  ],
                  border: Border.all(
                    color: isDark ? const Color(0x33FF2A85) : const Color(0x15FF2A85),
                    width: 1.5,
                  ),
                ),
                child: isMobile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildFilterDropdown(
                                  label: 'I am a',
                                  value: _selectedMyGender,
                                  items: const ['Man', 'Woman', 'Non-Binary'],
                                  onChanged: (v) => setState(() => _selectedMyGender = v!),
                                  isDark: isDark,
                                  isExpanded: true,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildFilterDropdown(
                                  label: 'Seeking a',
                                  value: _selectedSeekingGender,
                                  items: const ['Woman', 'Man', 'Everyone'],
                                  onChanged: (v) => setState(() => _selectedSeekingGender = v!),
                                  isDark: isDark,
                                  isExpanded: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _buildFilterDropdown(
                                  label: 'Age',
                                  value: _selectedAgeBracket,
                                  items: const ['All Ages', '18 - 23', '24 - 28', '29+'],
                                  onChanged: (v) => setState(() => _selectedAgeBracket = v!),
                                  isDark: isDark,
                                  isExpanded: true,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildFilterDropdown(
                                  label: 'Location',
                                  value: _selectedLocation,
                                  items: const ['All Cities', 'Delhi', 'Mumbai', 'Bengaluru', 'Pune', 'Goa'],
                                  onChanged: (v) => setState(() => _selectedLocation = v!),
                                  isDark: isDark,
                                  isExpanded: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            onChanged: (v) => setState(() => _searchKeyword = v),
                            decoration: InputDecoration(
                              labelText: 'Interest / Keyword',
                              hintText: 'e.g. Travel, Books',
                              prefixIcon: const Icon(Icons.search, size: 18, color: AppConstants.primaryPink),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: AppConstants.primaryGradient,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: AppConstants.primaryPink.withValues(alpha: 0.35),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton.icon(
                              onPressed: () {
                                setState(() => _currentView = WebDatingView.browseGrid);
                              },
                              icon: const Icon(Icons.search_rounded, color: Colors.white, size: 18),
                              label: const Text(
                                'Find Matches',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          Wrap(
                            spacing: 16,
                            runSpacing: 14,
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _buildFilterDropdown(
                                label: 'I am a',
                                value: _selectedMyGender,
                                items: const ['Man', 'Woman', 'Non-Binary'],
                                onChanged: (v) => setState(() => _selectedMyGender = v!),
                                isDark: isDark,
                              ),
                              _buildFilterDropdown(
                                label: 'Seeking a',
                                value: _selectedSeekingGender,
                                items: const ['Woman', 'Man', 'Everyone'],
                                onChanged: (v) => setState(() => _selectedSeekingGender = v!),
                                isDark: isDark,
                              ),
                              _buildFilterDropdown(
                                label: 'Age',
                                value: _selectedAgeBracket,
                                items: const ['All Ages', '18 - 23', '24 - 28', '29+'],
                                onChanged: (v) => setState(() => _selectedAgeBracket = v!),
                                isDark: isDark,
                              ),
                              _buildFilterDropdown(
                                label: 'Location',
                                value: _selectedLocation,
                                items: const ['All Cities', 'Delhi', 'Mumbai', 'Bengaluru', 'Pune', 'Goa'],
                                onChanged: (v) => setState(() => _selectedLocation = v!),
                                isDark: isDark,
                              ),
                              SizedBox(
                                width: 180,
                                child: TextField(
                                  onChanged: (v) => setState(() => _searchKeyword = v),
                                  decoration: InputDecoration(
                                    labelText: 'Interest / Keyword',
                                    hintText: 'e.g. Travel, Books',
                                    prefixIcon: const Icon(Icons.search, size: 18, color: AppConstants.primaryPink),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ),
                              Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  gradient: AppConstants.primaryGradient,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppConstants.primaryPink.withValues(alpha: 0.35),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    setState(() => _currentView = WebDatingView.browseGrid);
                                  },
                                  icon: const Icon(Icons.search_rounded, color: Colors.white, size: 18),
                                  label: const Text(
                                    'Find Matches',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    padding: const EdgeInsets.symmetric(horizontal: 20),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required bool isDark,
    bool isExpanded = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF271A37) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: AppConstants.primaryPink, fontWeight: FontWeight.bold),
          ),
          DropdownButton<String>(
            value: value,
            isExpanded: isExpanded,
            underline: const SizedBox.shrink(),
            dropdownColor: isDark ? const Color(0xFF271A37) : Colors.white,
            items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)))).toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  // --- View Switcher Tabs ---
  Widget _buildViewSwitcher(BuildContext context, bool isDark) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildViewPill(
                  view: WebDatingView.browseGrid,
                  title: 'Browse Singles',
                  icon: Icons.grid_view_rounded,
                  isDark: isDark,
                ),
                const SizedBox(width: 10),
                _buildViewPill(
                  view: WebDatingView.swipeDeck,
                  title: 'Swipe Deck (Image 1)',
                  icon: Icons.style_rounded,
                  isDark: isDark,
                ),
                const SizedBox(width: 10),
                _buildViewPill(
                  view: WebDatingView.matches,
                  title: 'Connections (Image 3)',
                  icon: Icons.favorite_rounded,
                  isDark: isDark,
                ),
                const SizedBox(width: 10),
                _buildViewPill(
                  view: WebDatingView.safetyCenter,
                  title: 'Safety Center (Image 2)',
                  icon: Icons.shield_rounded,
                  isDark: isDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildViewPill({
    required WebDatingView view,
    required String title,
    required IconData icon,
    required bool isDark,
  }) {
    final isSelected = _currentView == view;

    if (isSelected) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
            Icon(icon, size: 16, color: Colors.white),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      );
    }

    return InkWell(
      onTap: () => setState(() => _currentView = view),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF221634) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isDark ? Colors.white70 : const Color(0xFF475569)),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: isDark ? Colors.white70 : const Color(0xFF475569),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Main Content Sliver ---
  Widget _buildMainContentSliver(BuildContext context, bool isDark) {
    switch (_currentView) {
      case WebDatingView.browseGrid:
        return _buildProfilesGridSliver(context, isDark);
      case WebDatingView.swipeDeck:
        return SliverToBoxAdapter(child: _buildSwipeDeckSection(context, isDark));
      case WebDatingView.matches:
        return SliverToBoxAdapter(child: _buildMatchesSection(context, isDark));
      case WebDatingView.safetyCenter:
        return SliverToBoxAdapter(child: _buildPrivacyCenterSection(context, isDark));
    }
  }

  // --- Browse Grid ---
  Widget _buildProfilesGridSliver(BuildContext context, bool isDark) {
    final discovery = context.watch<DiscoveryProvider>();
    final allProfiles = discovery.profiles;

    final filtered = allProfiles.where((p) {
      if (_selectedSeekingGender == 'Woman' && p.gender != 'Female') return false;
      if (_selectedSeekingGender == 'Man' && p.gender != 'Male') return false;
      if (_selectedLocation != 'All Cities' && !p.location.contains(_selectedLocation)) return false;
      if (_selectedAgeBracket == '18 - 23' && (p.age < 18 || p.age > 23)) return false;
      if (_selectedAgeBracket == '24 - 28' && (p.age < 24 || p.age > 28)) return false;
      if (_selectedAgeBracket == '29+' && p.age < 29) return false;
      if (_searchKeyword.isNotEmpty) {
        final kw = _searchKeyword.toLowerCase();
        final matchesTag = p.tags.any((t) => t.toLowerCase().contains(kw));
        final matchesBio = p.bio.toLowerCase().contains(kw);
        final matchesName = p.name.toLowerCase().contains(kw);
        if (!matchesTag && !matchesBio && !matchesName) return false;
      }
      return true;
    }).toList();

    final width = MediaQuery.sizeOf(context).width;
    int crossAxisCount;
    double childAspectRatio;
    double spacing;
    if (width < 520) {
      crossAxisCount = 2;
      childAspectRatio = 0.65;
      spacing = 10;
    } else if (width < 800) {
      crossAxisCount = 2;
      childAspectRatio = 0.70;
      spacing = 14;
    } else if (width < 1100) {
      crossAxisCount = 3;
      childAspectRatio = 0.72;
      spacing = 18;
    } else {
      crossAxisCount = 4;
      childAspectRatio = 0.74;
      spacing = 18;
    }

    if (filtered.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Center(
            child: Column(
              children: [
                const Icon(Icons.search_off_rounded, size: 54, color: Colors.grey),
                const SizedBox(height: 12),
                const Text('No profiles match current filter criteria.', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () => setState(() {
                    _selectedSeekingGender = 'Everyone';
                    _selectedLocation = 'All Cities';
                    _selectedAgeBracket = 'All Ages';
                    _searchKeyword = '';
                  }),
                  child: const Text('Reset Search Filters', style: TextStyle(color: AppConstants.primaryPink)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: childAspectRatio,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final profile = filtered[index];
          return RepaintBoundary(
            child: _buildDatingCard(context, profile, isDark),
          );
        },
        childCount: filtered.length,
      ),
    );
  }

  Widget _buildDatingCard(BuildContext context, UserProfile profile, bool isDark) {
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
                            context.read<DiscoveryProvider>().swipeLike();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Liked ${profile.name}! Added to your Connections.'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          icon: Icon(Icons.favorite, color: Colors.white, size: isMobile ? 13 : 16),
                          label: Text(
                            'Connect',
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
                    const SizedBox(width: 6),
                    Container(
                      width: isMobile ? 30 : 38,
                      height: isMobile ? 30 : 38,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.chat_bubble_outline_rounded, color: Colors.white, size: isMobile ? 14 : 18),
                        padding: EdgeInsets.zero,
                        onPressed: () {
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

  // --- Swipe Deck View (Image 1) ---
  Widget _buildSwipeDeckSection(BuildContext context, bool isDark) {
    final discovery = context.watch<DiscoveryProvider>();
    final profile = discovery.currentProfile;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isMobile = screenWidth < 600;

    if (profile == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              const Icon(Icons.celebration_rounded, color: AppConstants.primaryPink, size: 54),
              const SizedBox(height: 12),
              const Text('You have reviewed all current profiles!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: discovery.reset,
                style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryPink),
                child: const Text('Reset Deck', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    final cardHeight = (screenHeight * 0.58).clamp(380.0, 560.0);
    final cardMaxWidth = isMobile ? screenWidth - 32 : 440.0;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: cardMaxWidth),
        child: Column(
          children: [
            SizedBox(
              height: cardHeight,
              child: _buildDatingCard(context, profile, isDark),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildDeckActionButton(
                  icon: Icons.replay_rounded,
                  color: const Color(0xFFFFB300),
                  onPressed: discovery.canRewind ? discovery.rewind : null,
                  size: isMobile ? 44 : 50,
                ),
                SizedBox(width: isMobile ? 12 : 16),
                _buildDeckActionButton(
                  icon: Icons.close_rounded,
                  color: const Color(0xFFFF3366),
                  onPressed: discovery.swipePass,
                  size: isMobile ? 52 : 60,
                ),
                SizedBox(width: isMobile ? 12 : 16),
                _buildDeckActionButton(
                  icon: Icons.star_rounded,
                  color: const Color(0xFF2979FF),
                  onPressed: discovery.swipeSuperLike,
                  size: isMobile ? 44 : 50,
                ),
                SizedBox(width: isMobile ? 12 : 16),
                _buildDeckActionButton(
                  icon: Icons.favorite_rounded,
                  color: const Color(0xFF00E676),
                  onPressed: discovery.swipeLike,
                  size: isMobile ? 52 : 60,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeckActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback? onPressed,
    double size = 50,
  }) {
    final isEnabled = onPressed != null;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: isEnabled ? 0.16 : 0.05),
        border: Border.all(
          color: isEnabled ? color : Colors.grey.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: IconButton(
        icon: Icon(icon, color: isEnabled ? color : Colors.grey),
        onPressed: onPressed,
      ),
    );
  }

  // --- Matches & Connections View (Image 3) ---
  Widget _buildMatchesSection(BuildContext context, bool isDark) {
    final connections = context.watch<ConnectionsProvider>();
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
            const SizedBox(height: 16),
            ...matches.map((m) => _buildConnectionCard(context, m, isDark)),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionCard(BuildContext context, MatchItem match, bool isDark) {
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

  // --- Safety & Privacy Center View (Image 1 & 2) ---
  Widget _buildPrivacyCenterSection(BuildContext context, bool isDark) {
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
              isDark: isDark,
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
              gradient: AppConstants.blueGradient,
              isDark: isDark,
              children: [
                CustomToggleTile(
                  icon: Icons.call_outlined,
                  iconColor: const Color(0xFFE91E63),
                  title: 'Hide Phone Number',
                  subtitle: 'Matches won\'t see your number',
                  value: settings.hidePhoneNumber,
                  onChanged: privacy.setHidePhoneNumber,
                ),
                CustomToggleTile(
                  icon: Icons.camera_alt_outlined,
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
              gradient: AppConstants.purpleGradient,
              isDark: isDark,
              children: [
                CustomToggleTile(
                  icon: Icons.nightlight_round,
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
    required LinearGradient gradient,
    required List<Widget> children,
    required bool isDark,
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

  // --- Eight Key Safety Features Showcase (Image 1) ---
  Widget _buildSafetyFeaturesSection(BuildContext context, bool isDark) {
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
                        title: 'Verified Profiles',
                        desc: 'Real & genuine people only',
                        isDark: isDark,
                        isSmall: isSmall,
                      ),
                      _buildFeatureTile(
                        icon: Icons.lock_outline_rounded,
                        title: 'Privacy & Safety',
                        desc: 'Your data & chats stay private',
                        isDark: isDark,
                        isSmall: isSmall,
                      ),
                      _buildFeatureTile(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: 'Smart Chat',
                        desc: 'Connect & chat instantly',
                        isDark: isDark,
                        isSmall: isSmall,
                      ),
                      _buildFeatureTile(
                        icon: Icons.camera_alt_outlined,
                        title: 'Screenshot Alerts',
                        desc: 'Get notified instantly',
                        isDark: isDark,
                        isSmall: isSmall,
                      ),
                      _buildFeatureTile(
                        icon: Icons.nightlight_round,
                        title: 'Night Safety Mode',
                        desc: 'Stay safer with smart time control',
                        isDark: isDark,
                        isSmall: isSmall,
                      ),
                      _buildFeatureTile(
                        icon: Icons.visibility_off_outlined,
                        title: 'Incognito Mode',
                        desc: 'Browse anonymously',
                        isDark: isDark,
                        isSmall: isSmall,
                      ),
                      _buildFeatureTile(
                        icon: Icons.female_rounded,
                        title: 'Ladies First',
                        desc: 'Girls can message first',
                        isDark: isDark,
                        isSmall: isSmall,
                      ),
                      _buildFeatureTile(
                        icon: Icons.workspace_premium_rounded,
                        title: 'HeartLink Premium',
                        desc: 'Unlock exclusive features & more',
                        isDark: isDark,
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
    required String title,
    required String desc,
    required bool isDark,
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
            child: Icon(icon, color: AppConstants.primaryPink, size: isSmall ? 18 : 22),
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

  // --- Play Store About Section (Detailed Specifications) ---
  Widget _buildPlayStoreAboutSection(BuildContext context, bool isDark) {
    final isMobile = MediaQuery.sizeOf(context).width < 680;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24, vertical: isMobile ? 28 : 40),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF160B24) : const Color(0xFFF8F4F9),
        border: Border(
          top: BorderSide(color: isDark ? const Color(0x22FF2A85) : const Color(0x15FF2A85)),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isMobile)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppConstants.onlineGreen.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.shop_two_rounded, color: AppConstants.onlineGreen, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'About this app • Google Play Official',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Offered by ${AppConstants.appOfferedBy}',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => DownloadAppDialog.openPlayStoreLink(context),
                        icon: const Icon(Icons.shop_two_rounded, color: Colors.white, size: 16),
                        label: const Text('Get It On Google Play', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.primaryPink,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                      ),
                    ),
                  ],
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppConstants.onlineGreen.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.shop_two_rounded, color: AppConstants.onlineGreen, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'About this app • Google Play Store Official',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Offered by ${AppConstants.appOfferedBy}',
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () => DownloadAppDialog.openPlayStoreLink(context),
                      icon: const Icon(Icons.shop_two_rounded, color: Colors.white, size: 16),
                      label: const Text('Get It On Google Play', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.primaryPink,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 24),

              // Specifications Grid
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(isMobile ? 16 : 20),
                decoration: BoxDecoration(
                  color: isDark ? AppConstants.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
                ),
                child: Wrap(
                  spacing: isMobile ? 20 : 32,
                  runSpacing: 16,
                  children: [
                    _buildPlayDetailItem('Version', AppConstants.appVersion),
                    _buildPlayDetailItem('Updated on', AppConstants.appUpdatedOn),
                    _buildPlayDetailItem('Requires Android', AppConstants.appRequiresAndroid),
                    _buildPlayDetailItem('Downloads', AppConstants.appDownloads),
                    _buildPlayDetailItem('Content rating', '${AppConstants.appContentRating} • Mature'),
                    _buildPlayDetailItem('Interactive elements', AppConstants.appInteractiveElements),
                    _buildPlayDetailItem('Permissions', 'View details (Camera, Storage, Push)'),
                    _buildPlayDetailItem('Offered by', AppConstants.appOfferedBy),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayDetailItem(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 3),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }

  // --- Dating.com Style Footer ---
  Widget _buildFooterSection(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF09040E) : const Color(0xFFF1F5F9),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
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
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppConstants.textDarkPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'SAFE • VERIFIED • RESPECTFUL DATING',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: AppConstants.primaryPink,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                '© 2026 HeartLink by Shivam Innovations. All rights reserved. '
                'Face biometric verification and screenshot protection patented technology.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white54 : Colors.black45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
