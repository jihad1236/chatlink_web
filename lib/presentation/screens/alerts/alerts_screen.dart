import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_asset_icon.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final alerts = [
      {
        'title': 'Screenshot Alert',
        'desc': 'A screenshot capture was detected during your recent session. Your privacy shield is active.',
        'time': '10m ago',
        'icon': AppIcons.camera,
        'color': const Color(0xFFFF9800),
      },
      {
        'title': 'Night Safety Mode Active',
        'desc': 'Late-night safety hours engaged (1:00 AM - 6:00 AM). Incoming chat invites are held safely.',
        'time': '1h ago',
        'icon': AppIcons.moon,
        'color': const Color(0xFF9C27B0),
      },
      {
        'title': 'Profile Verification Completed',
        'desc': 'Your identity was successfully verified. You now enjoy full Verified Member privileges!',
        'time': 'Yesterday',
        'icon': AppIcons.verify,
        'color': const Color(0xFF00E676),
      },
      {
        'title': 'Safety Shield HeartLink SOS Ready',
        'desc': 'Your emergency safe word is configured. You can type it anytime to disconnect and report safely.',
        'time': '2 days ago',
        'icon': AppIcons.security,
        'color': AppConstants.primaryPink,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Alerts (2)', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          itemCount: alerts.length,
          itemBuilder: (context, index) {
            final item = alerts[index];
            final color = item['color'] as Color;

            return RepaintBoundary(
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppConstants.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: index < 2 ? color.withValues(alpha: 0.5) : (isDark ? const Color(0x22FF2A85) : const Color(0x10000000)),
                    width: index < 2 ? 1.5 : 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: AppAssetIcon(item['icon'] as String, size: 24),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                item['title'] as String,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              Text(
                                item['time'] as String,
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item['desc'] as String,
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark ? Colors.white70 : const Color(0xFF475569),
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
