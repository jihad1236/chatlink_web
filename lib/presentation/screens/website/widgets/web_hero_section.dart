import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';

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
                                  items: const ['All Ages', '18 - 23', '24 - 28', '29+'],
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
                                  items: const ['All Cities', 'Delhi', 'Mumbai', 'Bengaluru', 'Pune', 'Goa'],
                                  onChanged: (v) => onLocationChanged(v!),
                                  isDark: isDark,
                                  isExpanded: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            onChanged: onKeywordChanged,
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
                              onPressed: onFindMatches,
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
                                value: selectedMyGender,
                                items: const ['Man', 'Woman', 'Non-Binary'],
                                onChanged: (v) => onMyGenderChanged(v!),
                                isDark: isDark,
                              ),
                              _buildFilterDropdown(
                                label: 'Seeking a',
                                value: selectedSeekingGender,
                                items: const ['Woman', 'Man', 'Everyone'],
                                onChanged: (v) => onSeekingGenderChanged(v!),
                                isDark: isDark,
                              ),
                              _buildFilterDropdown(
                                label: 'Age',
                                value: selectedAgeBracket,
                                items: const ['All Ages', '18 - 23', '24 - 28', '29+'],
                                onChanged: (v) => onAgeBracketChanged(v!),
                                isDark: isDark,
                              ),
                              _buildFilterDropdown(
                                label: 'Location',
                                value: selectedLocation,
                                items: const ['All Cities', 'Delhi', 'Mumbai', 'Bengaluru', 'Pune', 'Goa'],
                                onChanged: (v) => onLocationChanged(v!),
                                isDark: isDark,
                              ),
                              SizedBox(
                                width: 180,
                                child: TextField(
                                  onChanged: onKeywordChanged,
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
                                  onPressed: onFindMatches,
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
}
