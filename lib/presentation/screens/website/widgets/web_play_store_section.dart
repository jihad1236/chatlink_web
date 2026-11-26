import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/download_app_dialog.dart';

class WebPlayStoreSection extends StatelessWidget {
  final bool isDark;

  const WebPlayStoreSection({
    super.key,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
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
}
