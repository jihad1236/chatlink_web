import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/download_app_dialog.dart';
import '../../providers/discovery_provider.dart';
import 'widgets/web_widgets.dart';

export 'widgets/web_view_switcher.dart' show WebDatingView;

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

    return Scaffold(
      backgroundColor: isDark ? AppConstants.darkBackground : AppConstants.lightBackground,
      body: CustomScrollView(
        slivers: [
          // 1. Sticky Notification Banner for Guest / Admin switch
          SliverToBoxAdapter(
            child: WebRoleNoticeBanner(isDark: isDark),
          ),

          // 2. Dating.com Style Sticky Navigation Header
          SliverPersistentHeader(
            pinned: true,
            delegate: WebNavHeaderDelegate(
              height: 68,
              isDark: isDark,
              child: WebTopNav(
                currentView: _currentView,
                onViewChanged: (view) => setState(() => _currentView = view),
                isDark: isDark,
              ),
            ),
          ),

          // 3. High-Impact Dating.com Hero & Quick Matcher
          SliverToBoxAdapter(
            child: WebHeroSection(
              selectedMyGender: _selectedMyGender,
              selectedSeekingGender: _selectedSeekingGender,
              selectedLocation: _selectedLocation,
              selectedAgeBracket: _selectedAgeBracket,
              searchKeyword: _searchKeyword,
              onMyGenderChanged: (v) => setState(() => _selectedMyGender = v),
              onSeekingGenderChanged: (v) => setState(() => _selectedSeekingGender = v),
              onLocationChanged: (v) => setState(() => _selectedLocation = v),
              onAgeBracketChanged: (v) => setState(() => _selectedAgeBracket = v),
              onKeywordChanged: (v) => setState(() => _searchKeyword = v),
              onFindMatches: () => setState(() => _currentView = WebDatingView.browseGrid),
              isDark: isDark,
            ),
          ),

          // 4. View Switcher Tabs (Browse Singles, Swipe Deck, Matches, Privacy Center)
          SliverToBoxAdapter(
            child: WebViewSwitcher(
              currentView: _currentView,
              onViewChanged: (view) => setState(() => _currentView = view),
              isDark: isDark,
            ),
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
            child: WebSafetyFeaturesSection(isDark: isDark),
          ),

          // 7. Play Store About & Device Compatibility Section
          SliverToBoxAdapter(
            child: WebPlayStoreSection(isDark: isDark),
          ),

          // 8. Footer Section
          SliverToBoxAdapter(
            child: WebFooterSection(isDark: isDark),
          ),
        ],
      ),
    );
  }

  // --- Main Content Sliver ---
  Widget _buildMainContentSliver(BuildContext context, bool isDark) {
    switch (_currentView) {
      case WebDatingView.browseGrid:
        return _buildProfilesGridSliver(context, isDark);
      case WebDatingView.swipeDeck:
        return SliverToBoxAdapter(child: WebSwipeDeckSection(isDark: isDark));
      case WebDatingView.matches:
        return SliverToBoxAdapter(child: WebMatchesSection(isDark: isDark));
      case WebDatingView.safetyCenter:
        return SliverToBoxAdapter(child: WebSafetyCenterSection(isDark: isDark));
    }
  }

  // --- Browse Grid Sliver ---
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
            child: WebDatingCard(profile: profile, isDark: isDark),
          );
        },
        childCount: filtered.length,
      ),
    );
  }
}
