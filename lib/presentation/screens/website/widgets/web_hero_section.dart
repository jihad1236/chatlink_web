import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_asset_icon.dart';

class WebHeroSection extends StatelessWidget {
  final String selectedMyGender;
  final String selectedSeekingGender;
  final String selectedLocation;
  final String selectedAgeBracket;
  final String searchKeyword;
  final ValueChanged<String> onMyGenderChanged;
  final ValueChanged<String> onSeekingGenderChanged;
  final ValueChanged<String> onLocationChanged;
  final ValueChanged<String> onAgeBracketChanged;
  final ValueChanged<String> onKeywordChanged;
  final VoidCallback onFindMatches;
  final bool isDark;

  const WebHeroSection({
    super.key,
    required this.selectedMyGender,
    required this.selectedSeekingGender,
    required this.selectedLocation,
    required this.selectedAgeBracket,
    required this.searchKeyword,
    required this.onMyGenderChanged,
    required this.onSeekingGenderChanged,
    required this.onLocationChanged,
    required this.onAgeBracketChanged,
    required this.onKeywordChanged,
    required this.onFindMatches,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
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
                    const AppAssetIcon(AppIcons.security, size: 15),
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
                  color: isDark ? const Color(0xFF190F26) : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppConstants.primaryPink.withValues(
                        alpha: isDark ? 0.22 : 0.12,
                      ),
                      blurRadius: 32,
                      offset: const Offset(0, 12),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.28 : 0.04,
                      ),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: isDark
                        ? const Color(0x40FF2A85)
                        : const Color(0x22FF2A85),
                    width: 1.4,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!isMobile) ...[
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              gradient: AppConstants.primaryGradient,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Quick Match Finder',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                                color: isDark
                                    ? Colors.white
                                    : AppConstants.textDarkPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppConstants.primaryPink.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Instant Filter',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppConstants.primaryPink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (isMobile)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildFilterDropdown(
                                  label: 'I am a',
                                  value: selectedMyGender,
                                  items: const ['Man', 'Woman', 'Non-Binary'],
                                  onChanged: (v) => onMyGenderChanged(v!),
                                  isDark: isDark,
                                  isExpanded: true,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildFilterDropdown(
                                  label: 'Seeking a',
                                  value: selectedSeekingGender,
                                  items: const ['Woman', 'Man', 'Everyone'],
                                  onChanged: (v) => onSeekingGenderChanged(v!),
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
                                  value: selectedAgeBracket,
                                  items: const [
                                    'All Ages',
                                    '18 - 23',
                                    '24 - 28',
                                    '29+',
                                  ],
                                  onChanged: (v) => onAgeBracketChanged(v!),
                                  isDark: isDark,
                                  isExpanded: true,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildFilterDropdown(
                                  label: 'Location',
                                  value: selectedLocation,
                                  items: const [
                                    'All Cities',
                                    'Delhi',
                                    'Mumbai',
                                    'Bengaluru',
                                    'Pune',
                                    'Goa',
                                  ],
                                  onChanged: (v) => onLocationChanged(v!),
                                  isDark: isDark,
                                  isExpanded: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _buildKeywordField(isDark),
                          const SizedBox(height: 12),
                          _buildFindMatchesButton(fullWidth: true),
                        ],
                      )
                    else
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isWideDesktop = constraints.maxWidth >= 900;
                          if (isWideDesktop) {
                            return Row(
                              children: [
                                Expanded(
                                  flex: 12,
                                  child: _buildFilterDropdown(
                                    label: 'I am a',
                                    value: selectedMyGender,
                                    items: const ['Man', 'Woman', 'Non-Binary'],
                                    onChanged: (v) => onMyGenderChanged(v!),
                                    isDark: isDark,
                                    isExpanded: true,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 12,
                                  child: _buildFilterDropdown(
                                    label: 'Seeking a',
                                    value: selectedSeekingGender,
                                    items: const ['Woman', 'Man', 'Everyone'],
                                    onChanged: (v) =>
                                        onSeekingGenderChanged(v!),
                                    isDark: isDark,
                                    isExpanded: true,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 11,
                                  child: _buildFilterDropdown(
                                    label: 'Age',
                                    value: selectedAgeBracket,
                                    items: const [
                                      'All Ages',
                                      '18 - 23',
                                      '24 - 28',
                                      '29+',
                                    ],
                                    onChanged: (v) => onAgeBracketChanged(v!),
                                    isDark: isDark,
                                    isExpanded: true,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 13,
                                  child: _buildFilterDropdown(
                                    label: 'Location',
                                    value: selectedLocation,
                                    items: const [
                                      'All Cities',
                                      'Delhi',
                                      'Mumbai',
                                      'Bengaluru',
                                      'Pune',
                                      'Goa',
                                    ],
                                    onChanged: (v) => onLocationChanged(v!),
                                    isDark: isDark,
                                    isExpanded: true,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 18,
                                  child: _buildKeywordField(isDark),
                                ),
                                const SizedBox(width: 12),
                                _buildFindMatchesButton(fullWidth: false),
                              ],
                            );
                          }
                          return Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              SizedBox(
                                width: 150,
                                child: _buildFilterDropdown(
                                  label: 'I am a',
                                  value: selectedMyGender,
                                  items: const ['Man', 'Woman', 'Non-Binary'],
                                  onChanged: (v) => onMyGenderChanged(v!),
                                  isDark: isDark,
                                  isExpanded: true,
                                ),
                              ),
                              SizedBox(
                                width: 150,
                                child: _buildFilterDropdown(
                                  label: 'Seeking a',
                                  value: selectedSeekingGender,
                                  items: const ['Woman', 'Man', 'Everyone'],
                                  onChanged: (v) => onSeekingGenderChanged(v!),
                                  isDark: isDark,
                                  isExpanded: true,
                                ),
                              ),
                              SizedBox(
                                width: 140,
                                child: _buildFilterDropdown(
                                  label: 'Age',
                                  value: selectedAgeBracket,
                                  items: const [
                                    'All Ages',
                                    '18 - 23',
                                    '24 - 28',
                                    '29+',
                                  ],
                                  onChanged: (v) => onAgeBracketChanged(v!),
                                  isDark: isDark,
                                  isExpanded: true,
                                ),
                              ),
                              SizedBox(
                                width: 155,
                                child: _buildFilterDropdown(
                                  label: 'Location',
                                  value: selectedLocation,
                                  items: const [
                                    'All Cities',
                                    'Delhi',
                                    'Mumbai',
                                    'Bengaluru',
                                    'Pune',
                                    'Goa',
                                  ],
                                  onChanged: (v) => onLocationChanged(v!),
                                  isDark: isDark,
                                  isExpanded: true,
                                ),
                              ),
                              SizedBox(
                                width: 190,
                                child: _buildKeywordField(isDark),
                              ),
                              _buildFindMatchesButton(fullWidth: false),
                            ],
                          );
                        },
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

  Widget _buildKeywordField(bool isDark) {
    return SizedBox(
      height: 54,
      child: TextField(
        onChanged: onKeywordChanged,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          labelText: 'Interest / Keyword',
          labelStyle: const TextStyle(
            fontSize: 11,
            color: AppConstants.primaryPink,
            fontWeight: FontWeight.bold,
          ),
          hintText: 'Travel, Books...',
          hintStyle: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.white38 : Colors.black38,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 18,
            color: AppConstants.primaryPink,
          ),
          filled: true,
          fillColor: isDark ? const Color(0xFF251836) : const Color(0xFFF8FAFC),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppConstants.primaryPink,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFindMatchesButton({required bool fullWidth}) {
    return Container(
      height: 54,
      width: fullWidth ? double.infinity : null,
      decoration: BoxDecoration(
        gradient: AppConstants.primaryGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppConstants.primaryPink.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: onFindMatches,
        icon: const Icon(Icons.search_rounded, color: Colors.white, size: 18),
        label: const Text(
          'Find Matches',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 14,
            letterSpacing: 0.2,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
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
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF251836) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AppConstants.primaryPink,
              fontWeight: FontWeight.bold,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: isExpanded,
              isDense: true,
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
              dropdownColor: isDark ? const Color(0xFF271A37) : Colors.white,
              items: items
                  .map(
                    (e) => DropdownMenuItem(
                      value: e,
                      child: Text(
                        e,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(growable: false),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
