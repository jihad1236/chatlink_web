import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_asset_icon.dart';
import '../../../core/widgets/optimized_image.dart';
import '../../../core/widgets/trust_badge.dart';
import '../../providers/auth_provider.dart';
import '../../providers/discovery_provider.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final Set<String> _bannedUserIds = {};
  final Map<String, String> _customTrustLevels = {};

  final List<Map<String, String>> _emergencyIncidentLogs = [
    {
      'type': 'Emergency Safe Word Detected',
      'user': 'Priya Sharma (ID: p1)',
      'trigger': 'heartlink sos',
      'action': 'Auto-Isolated Session • Log Preserved',
      'time': '12 mins ago',
      'status': 'Under Review',
    },
    {
      'type': 'Screenshot Alert Fired',
      'user': 'Swapnil (ID: p2)',
      'trigger': 'OS Screen Capture',
      'action': 'Sender Flagged • Watermark Recorded',
      'time': '45 mins ago',
      'status': 'Resolved',
    },
    {
      'type': 'Face Biometric Match',
      'user': 'Ananya (ID: p4)',
      'trigger': 'Liveness Verification Pass',
      'action': 'Upgraded to HIGH TRUST',
      'time': '2 hours ago',
      'status': 'Approved',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();
    final discovery = context.watch<DiscoveryProvider>();
    final users = discovery.profiles;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0C0512) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF190D26) : Colors.white,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.redAccent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.redAccent, size: 22),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'HeartLink Admin Console',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                Text(
                  'Shivam Innovations • Superuser Security Portal',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              auth.logout();
            },
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent, size: 18),
            label: const Text('Exit Admin', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overview Metric Cards
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _buildStatCard(
                  title: 'Total Community Members',
                  value: '1,420',
                  icon: Icons.people_alt_rounded,
                  color: AppConstants.primaryPink,
                  isDark: isDark,
                ),
                _buildStatCard(
                  title: 'Active Today',
                  value: '388',
                  icon: Icons.bolt_rounded,
                  color: AppConstants.onlineGreen,
                  isDark: isDark,
                ),
                _buildStatCard(
                  title: 'Verified Badges Issued',
                  value: '1,120',
                  icon: Icons.verified_user_rounded,
                  assetIconPath: AppIcons.verify,
                  color: AppConstants.verifiedGold,
                  isDark: isDark,
                ),
                _buildStatCard(
                  title: 'Security Incidents',
                  value: '3 Pending',
                  icon: Icons.security_rounded,
                  assetIconPath: AppIcons.security,
                  color: Colors.redAccent,
                  isDark: isDark,
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Google Play App Metadata Status Card (from user details)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? AppConstants.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppConstants.primaryPink.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.android_rounded, color: AppConstants.onlineGreen),
                          SizedBox(width: 8),
                          Text(
                            'Play Store Production Release Status',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppConstants.onlineGreen.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text('Live on Store', style: TextStyle(color: AppConstants.onlineGreen, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 24,
                    runSpacing: 10,
                    children: [
                      _buildMetaItem('Version', AppConstants.appVersion),
                      _buildMetaItem('Updated On', AppConstants.appUpdatedOn),
                      _buildMetaItem('Requirements', AppConstants.appRequiresAndroid),
                      _buildMetaItem('Downloads', AppConstants.appDownloads),
                      _buildMetaItem('Content Rating', AppConstants.appContentRating),
                      _buildMetaItem('Offered By', AppConstants.appOfferedBy),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // User Management Table / List
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Community User Management',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${users.length} Registered Singles',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                color: isDark ? AppConstants.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: users.length,
                separatorBuilder: (context, index) => Divider(color: isDark ? Colors.white10 : const Color(0xFFE2E8F0), height: 1),
                itemBuilder: (context, index) {
                  final user = users[index];
                  final isBanned = _bannedUserIds.contains(user.id);
                  final trust = _customTrustLevels[user.id] ?? user.trustLevel;

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        ClipOval(
                          child: OptimizedImage(
                            imagePath: user.imagePath,
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                            cacheWidth: 100,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '${user.name}, ${user.age}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      decoration: isBanned ? TextDecoration.lineThrough : null,
                                      color: isBanned ? Colors.red : (isDark ? Colors.white : Colors.black87),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  TrustBadge(status: trust, isPill: true),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${user.location} • ${user.email}',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),

                        // Upgrade Trust Button
                        PopupMenuButton<String>(
                          tooltip: 'Change Trust Level',
                          initialValue: trust,
                          onSelected: (lvl) {
                            setState(() {
                              _customTrustLevels[user.id] = lvl;
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Updated ${user.name} trust to $lvl')),
                            );
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'VERIFIED', child: Text('Set: VERIFIED')),
                            PopupMenuItem(value: 'HIGH TRUST', child: Text('Set: HIGH TRUST')),
                            PopupMenuItem(value: 'LOW TRUST', child: Text('Set: LOW TRUST')),
                          ],
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppConstants.primaryPink.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppAssetIcon(AppIcons.security, size: 14),
                                SizedBox(width: 4),
                                Text('Trust Badge', style: TextStyle(color: AppConstants.primaryPink, fontSize: 11, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Ban / Unban Toggle Button
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              if (isBanned) {
                                _bannedUserIds.remove(user.id);
                              } else {
                                _bannedUserIds.add(user.id);
                              }
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isBanned ? Colors.green : Colors.redAccent,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: Text(
                            isBanned ? 'Unban' : 'Ban User',
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 28),

            // Emergency SOS Logs Section
            const Text(
              'Live Safety Shield & Emergency Logs',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                color: isDark ? AppConstants.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _emergencyIncidentLogs.length,
                separatorBuilder: (context, index) => Divider(color: isDark ? Colors.white10 : const Color(0xFFE2E8F0), height: 1),
                itemBuilder: (context, index) {
                  final log = _emergencyIncidentLogs[index];
                  return ListTile(
                    leading: const Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent),
                    title: Text(log['type']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text('${log['user']} • Trigger: "${log['trigger']}"\nAction: ${log['action']}', style: const TextStyle(fontSize: 12)),
                    trailing: Text(log['time']!, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    String? assetIconPath,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      width: 240,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppConstants.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: assetIconPath != null
                ? AppAssetIcon(assetIconPath, size: 24)
                : Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
