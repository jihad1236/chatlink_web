import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_asset_icon.dart';
import '../../../core/widgets/optimized_image.dart';
import '../../../core/widgets/trust_badge.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/firebase_auth_repository.dart';
import '../../../data/services/toppay_service.dart';
import '../../../domain/models/user_profile.dart';
import '../../providers/auth_provider.dart';
import '../../providers/discovery_provider.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final Set<String> _bannedUserIds = {};
  final Set<String> _deletedUserIds = {};
  final Map<String, String> _customTrustLevels = {};
  List<UserProfile>? _firestoreUsers;
  bool _isLoadingUsers = false;

  final TopPayService _topPayService = TopPayService();
  TopPayMerchantBalance? _merchantBalance;
  TopPayHealthResult? _gatewayHealth;
  List<Map<String, dynamic>> _payinRecords = [];
  List<Map<String, dynamic>> _payoutRecords = [];
  bool _isLoadingTopPay = false;
  String? _topPayError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUsers(forceRefresh: false);
      _loadTopPayData();
    });
  }

  Future<void> _loadTopPayData() async {
    setState(() {
      _isLoadingTopPay = true;
      _topPayError = null;
    });
    try {
      final results = await Future.wait([
        _topPayService.getMerchantBalance(),
        _topPayService.checkHealth(),
        _topPayService.fetchPayinRecords(limit: 10),
        _topPayService.fetchPayoutRecords(limit: 10),
      ]);
      if (!mounted) return;
      setState(() {
        _merchantBalance = results[0] as TopPayMerchantBalance;
        _gatewayHealth = results[1] as TopPayHealthResult;
        _payinRecords = results[2] as List<Map<String, dynamic>>;
        _payoutRecords = results[3] as List<Map<String, dynamic>>;
        _isLoadingTopPay = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingTopPay = false;
        _topPayError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _refreshOrderStatus({
    required String orderNum,
    required bool isPayout,
    String? userId,
  }) async {
    try {
      final query = isPayout
          ? await _topPayService.queryPayoutOrder(orderNum: orderNum)
          : await _topPayService.queryPayOrder(orderNum: orderNum);
      if (isPayout) {
        await _topPayService.updatePayoutStatus(query: query, userId: userId);
      } else {
        await _topPayService.updatePayinStatus(query: query, userId: userId);
      }
      await _loadTopPayData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$orderNum updated: ${query.statusLabel} (${query.status})'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _loadUsers({required bool forceRefresh}) async {
    final authRepo = context.read<AuthRepository>();
    if (authRepo is! FirebaseAuthRepository) return;
    setState(() => _isLoadingUsers = true);
    try {
      final fetched = await authRepo.fetchUsers(forceRefresh: forceRefresh);
      if (!mounted) return;
      setState(() {
        _firestoreUsers = fetched;
        _isLoadingUsers = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingUsers = false);
    }
  }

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
            onPressed: () async {
              final navigator = Navigator.of(context);
              await auth.logout();
              if (!mounted) return;
              navigator.popUntil((route) => route.isFirst);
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

            // TopPay Merchant Balance, Health & Payin/Payout Monitor
            _buildTopPayAdminSection(isDark),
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

            // User Management Table / List (Live from Firestore `users` collection)
            _buildFirestoreUsersSection(context, isDark, users),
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

  Widget _buildFirestoreUsersSection(
    BuildContext context,
    bool isDark,
    List<UserProfile> fallbackUsers,
  ) {
    final authRepo = context.read<AuthRepository>();
    if (authRepo is FirebaseAuthRepository) {
      final firestoreUsers = _firestoreUsers ?? const <UserProfile>[];
      final displayUsers = (firestoreUsers.isNotEmpty
              ? firestoreUsers
              : fallbackUsers)
          .where((u) => !_deletedUserIds.contains(u.id))
          .toList(growable: false);
      return _buildUsersListCard(
        context,
        isDark,
        displayUsers,
        isLiveFirestore: firestoreUsers.isNotEmpty,
        firebaseRepo: authRepo,
      );
    }
    final filteredFallback = fallbackUsers
        .where((u) => !_deletedUserIds.contains(u.id))
        .toList(growable: false);
    return _buildUsersListCard(context, isDark, filteredFallback);
  }

  Widget _buildUsersListCard(
    BuildContext context,
    bool isDark,
    List<UserProfile> users, {
    bool isLiveFirestore = false,
    FirebaseAuthRepository? firebaseRepo,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Text(
                  'Users Collection',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                if (isLiveFirestore) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppConstants.onlineGreen.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Firestore',
                      style: TextStyle(
                        color: AppConstants.onlineGreen,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
                if (firebaseRepo != null) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Refresh Users',
                    onPressed: _isLoadingUsers
                        ? null
                        : () => _loadUsers(forceRefresh: true),
                    icon: _isLoadingUsers
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh_rounded, size: 18),
                  ),
                ],
              ],
            ),
            Text(
              '${users.length} Registered Users',
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppConstants.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
            ),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: users.length,
            separatorBuilder: (context, index) => Divider(
              color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
              height: 1,
            ),
            itemBuilder: (context, index) {
              final user = users[index];
              final isBanned = _bannedUserIds.contains(user.id);
              final trust = _customTrustLevels[user.id] ?? user.trustLevel;

              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                              Flexible(
                                child: Text(
                                  '${user.name}, ${user.age}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    decoration: isBanned
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: isBanned
                                        ? Colors.red
                                        : (isDark
                                            ? Colors.white
                                            : Colors.black87),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              TrustBadge(status: trust, isPill: true),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${user.gender} • ${user.location} • ${user.email}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (user.bio.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              user.bio,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.white70
                                    : Colors.black54,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          if (user.tags.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: user.tags
                                  .take(4)
                                  .map(
                                    (t) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppConstants.primaryPink
                                            .withValues(alpha: 0.1),
                                        borderRadius:
                                            BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        t,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: AppConstants.primaryPink,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(growable: false),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Upgrade Trust Button
                    PopupMenuButton<String>(
                      tooltip: 'Change Trust Level',
                      initialValue: trust,
                      onSelected: (lvl) async {
                        setState(() {
                          _customTrustLevels[user.id] = lvl;
                        });
                        if (firebaseRepo != null) {
                          try {
                            await firebaseRepo.updateUserTrustLevel(
                              user.id,
                              lvl,
                            );
                          } catch (_) {}
                        }
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                                Text('Updated ${user.name} trust to $lvl'),
                          ),
                        );
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'VERIFIED',
                          child: Text('Set: VERIFIED'),
                        ),
                        PopupMenuItem(
                          value: 'HIGH TRUST',
                          child: Text('Set: HIGH TRUST'),
                        ),
                        PopupMenuItem(
                          value: 'LOW TRUST',
                          child: Text('Set: LOW TRUST'),
                        ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color:
                              AppConstants.primaryPink.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppAssetIcon(AppIcons.security, size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Trust Badge',
                              style: TextStyle(
                                color: AppConstants.primaryPink,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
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
                        backgroundColor:
                            isBanned ? Colors.green : Colors.redAccent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        isBanned ? 'Unban' : 'Ban User',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Delete User Button
                    IconButton(
                      tooltip: 'Delete User',
                      onPressed: () => _confirmDeleteUser(
                        context,
                        user,
                        firebaseRepo: firebaseRepo,
                      ),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDeleteUser(
    BuildContext context,
    UserProfile user, {
    FirebaseAuthRepository? firebaseRepo,
  }) async {
    final currentAdminId = context.read<AuthProvider>().currentUser?.id;
    if (user.id == currentAdminId || user.isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Admin accounts cannot be deleted here.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete User?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Remove ${user.name} (${user.email}) from the Firestore users collection?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    if (firebaseRepo != null) {
      try {
        await firebaseRepo.deleteUser(user.id);
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete user: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }
    }

    setState(() {
      _deletedUserIds.add(user.id);
      _firestoreUsers = _firestoreUsers
          ?.where((u) => u.id != user.id)
          .toList(growable: false);
    });

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted ${user.name} from users collection.'),
      ),
    );
  }

  Widget _buildTopPayAdminSection(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppConstants.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.account_balance_wallet_rounded,
                      color: Colors.green, size: 22),
                  SizedBox(width: 8),
                  Text(
                    'TopPay Merchant Gateway & Orders',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              IconButton(
                onPressed: _isLoadingTopPay ? null : _loadTopPayData,
                icon: _isLoadingTopPay
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh_rounded),
                tooltip: 'Refresh TopPay Balance & Orders',
              ),
            ],
          ),
          if (_topPayError != null) ...[
            const SizedBox(height: 8),
            Text(
              _topPayError!,
              style: const TextStyle(color: Colors.redAccent, fontSize: 12),
            ),
          ],
          const SizedBox(height: 12),
          if (_merchantBalance != null || _gatewayHealth != null)
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                if (_merchantBalance != null) ...[
                  _buildMiniMetric(
                    'Merchant Balance',
                    '₹${_merchantBalance!.balance}',
                    Colors.green,
                    isDark,
                  ),
                  _buildMiniMetric(
                    'Total Amount',
                    '₹${_merchantBalance!.totalAmount}',
                    Colors.blueAccent,
                    isDark,
                  ),
                  _buildMiniMetric(
                    'Frozen Amount',
                    '₹${_merchantBalance!.freeze}',
                    Colors.orangeAccent,
                    isDark,
                  ),
                ],
                if (_gatewayHealth != null)
                  _buildMiniMetric(
                    'Gateway Health',
                    '${_gatewayHealth!.status.toUpperCase()} (${_gatewayHealth!.uptime.toStringAsFixed(0)}s)',
                    Colors.teal,
                    isDark,
                  ),
              ],
            ),
          const SizedBox(height: 16),
          const Text(
            'Recent Pay-In Orders (Firestore: payin)',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 8),
          _buildOrderMonitorList(_payinRecords, isPayout: false, isDark: isDark),
          const SizedBox(height: 16),
          const Text(
            'Recent Payout Orders (Firestore: payout)',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 8),
          _buildOrderMonitorList(_payoutRecords, isPayout: true, isDark: isDark),
        ],
      ),
    );
  }

  Widget _buildMiniMetric(
    String label,
    String value,
    Color color,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Colors.white60 : Colors.black54,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderMonitorList(
    List<Map<String, dynamic>> records, {
    required bool isPayout,
    required bool isDark,
  }) {
    if (records.isEmpty) {
      return Text(
        isPayout ? 'No payout records yet.' : 'No pay-in records yet.',
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      );
    }
    return Column(
      children: records.map((rec) {
        final orderNum = (rec['orderNum'] ?? rec['id'] ?? '').toString();
        final userName = (rec['userName'] ?? 'Guest').toString();
        final amount = (rec['inrAmount'] ?? rec['orderAmount'] ?? '0').toString();
        final status = (rec['status'] ?? 'created').toString();
        final userId = rec['userId']?.toString();

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? Colors.white10 : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$orderNum • ₹$amount',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      'User: $userName • Status: $status',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.sync_rounded, size: 18),
                tooltip: 'Query Live Status',
                onPressed: orderNum.isEmpty
                    ? null
                    : () => _refreshOrderStatus(
                          orderNum: orderNum,
                          isPayout: isPayout,
                          userId: userId,
                        ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
