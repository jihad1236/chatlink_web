import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/app_asset_icon.dart';
import '../../../data/services/toppay_service.dart';
import '../../../domain/models/wallet_transaction.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart';
import 'convert_dollars_dialog.dart';
import 'toppay_deposit_dialog.dart';
import 'toppay_withdraw_dialog.dart';
import 'transfer_points_dialog.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final wallet = context.watch<WalletProvider>();

    final filteredTransactions = wallet.transactions.where((tx) {
      if (_selectedFilter == 'All') return true;
      if (_selectedFilter == 'Deposits') return tx.isCredit;
      if (_selectedFilter == 'Calls') {
        return tx.title.contains('Call') || tx.title.contains('Live');
      }
      if (_selectedFilter == 'Rewards') {
        return tx.title.contains('Bonus') || tx.title.contains('Reward');
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: isDark
          ? AppConstants.darkBackground
          : AppConstants.lightBackground,
      appBar: AppBar(
        title: const Text(
          'HeartLink Wallet & Points',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        elevation: 0,
      ),
      body: WebContentWrapper(
        maxWidth: 720,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Main Obsidian Balance Card
              _buildMainBalanceCard(context, wallet, isDark),
              const SizedBox(height: 16),

              // 4 Quick Action Buttons
              _buildQuickActionsRow(context, wallet, isDark),
              const SizedBox(height: 20),

              // Calling Rates Banner
              _buildCallingRatesBanner(context, wallet, isDark),
              const SizedBox(height: 24),

              // Transaction History Section Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Transaction History',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  _buildFilterDropdown(isDark),
                ],
              ),
              const SizedBox(height: 12),

              // Transaction Items List
              if (filteredTransactions.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 36),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      const Icon(
                        Icons.receipt_long_rounded,
                        size: 48,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No $_selectedFilter transactions yet.',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...filteredTransactions.map(
                  (tx) => _buildTransactionTile(tx, isDark),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainBalanceCard(
    BuildContext context,
    WalletProvider wallet,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF280A3C), Color(0xFF13051E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppConstants.primaryPink.withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppConstants.primaryPink.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppConstants.primaryPink.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.monetization_on_rounded,
                      color: Colors.amber,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Available Points',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Points Number
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${wallet.pointsBalance}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Points',
                style: TextStyle(
                  color: AppConstants.primaryPink,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Dollar Equivalent
          Row(
            children: [
              const Icon(
                Icons.currency_exchange_rounded,
                color: Color(0xFF00E676),
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                'Real Value: ${wallet.dollarBalanceFormatted} USD',
                style: const TextStyle(
                  color: Color(0xFF00E676),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                '• 100 Pts = \$1.00',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: Colors.white12),
          const SizedBox(height: 8),

          // Call Minutes Available
          Row(
            children: [
              const AppAssetIcon(AppIcons.telephoneCall, size: 17),
              const SizedBox(width: 8),
              Text(
                '${wallet.availableCallMinutes} Minutes of HD Calls Available',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              const Text(
                '100 Pts/Min',
                style: TextStyle(
                  color: AppConstants.primaryPink,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsRow(
    BuildContext context,
    WalletProvider wallet,
    bool isDark,
  ) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.spaceBetween,
      children: [
        _buildActionButton(
          icon: Icons.add_circle_outline_rounded,
          gradient: const LinearGradient(
            colors: [Color(0xFF00B0FF), Color(0xFF00E676)],
          ),
          title: 'Deposit',
          subtitle: 'Instant INR',
          onTap: () => TopPayDepositDialog.show(context),
        ),
        _buildActionButton(
          icon: Icons.account_balance_wallet_rounded,
          gradient: const LinearGradient(
            colors: [Color(0xFF7C4DFF), Color(0xFFFF4081)],
          ),
          title: 'Withdraw',
          subtitle: 'Bank & UPI',
          onTap: () => TopPayWithdrawDialog.show(context),
        ),
        _buildActionButton(
          icon: Icons.send_rounded,
          gradient: AppConstants.primaryGradient,
          title: 'Transfer Points',
          subtitle: 'Send to Match',
          onTap: () => TransferPointsDialog.show(context),
        ),
        _buildActionButton(
          icon: Icons.currency_exchange_rounded,
          gradient: const LinearGradient(
            colors: [Color(0xFF00E676), Color(0xFF00897B)],
          ),
          title: 'Convert to \$',
          subtitle: 'USD Cashout',
          onTap: () => ConvertDollarsDialog.show(context),
        ),
        _buildActionButton(
          icon: Icons.card_giftcard_rounded,
          gradient: AppConstants.orangeGradient,
          title: 'Daily Bonus',
          subtitle: wallet.canClaimDaily
              ? '+10 Points Ready!'
              : wallet.timeUntilNextDailyClaim,
          badge: wallet.canClaimDaily ? 'NEW' : null,
          onTap: () async {
            if (!wallet.canClaimDaily) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Next reward in: ${wallet.timeUntilNextDailyClaim}',
                  ),
                ),
              );
              return;
            }
            final success = await wallet.claimDailyBonus();
            if (success && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    '🎁 +10 Points claimed! Added to your balance.',
                  ),
                  backgroundColor: AppConstants.primaryPink,
                ),
              );
            }
          },
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required LinearGradient gradient,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    String? badge,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 155,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF1E112B)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppConstants.primaryPink.withValues(alpha: 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: Colors.white, size: 18),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              maxLines: 1,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCallingRatesBanner(
    BuildContext context,
    WalletProvider wallet,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1125) : const Color(0xFFFDF2F7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppConstants.primaryPink.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: AppConstants.primaryGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const AppAssetIcon(AppIcons.telephoneCall, size: 24),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '100 Points = 1 Minute Talk Time',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                SizedBox(height: 2),
                Text(
                  'Encrypted HD Voice, Video Calls & Live Sessions automatically deduct 100 Pts/min.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF221634) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: DropdownButton<String>(
        value: _selectedFilter,
        underline: const SizedBox.shrink(),
        dropdownColor: isDark ? const Color(0xFF221634) : Colors.white,
        items: ['All', 'Deposits', 'Calls', 'Rewards'].map((f) {
          return DropdownMenuItem(
            value: f,
            child: Text(f, style: const TextStyle(fontSize: 12)),
          );
        }).toList(),
        onChanged: (val) {
          if (val != null) setState(() => _selectedFilter = val);
        },
      ),
    );
  }

  Future<void> _queryOrderStatus(WalletTransaction tx) async {
    final orderNum = tx.referenceId;
    if (orderNum == null || orderNum.isEmpty) return;

    final service = TopPayService();
    final isPayout = tx.type == TransactionType.topPayPayout ||
        orderNum.startsWith('CASH_');

    try {
      final query = isPayout
          ? await service.queryPayoutOrder(orderNum: orderNum)
          : await service.queryPayOrder(orderNum: orderNum);

      if (!mounted) return;
      String? userId;
      try {
        userId = context.read<AuthProvider>().currentUser?.id;
      } catch (_) {}

      if (isPayout) {
        await service.updatePayoutStatus(query: query, userId: userId);
      } else {
        await service.updatePayinStatus(query: query, userId: userId);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Order $orderNum: ${query.statusLabel} (₹${query.realAmount.isNotEmpty ? query.realAmount : query.orderAmount})',
          ),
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

  Widget _buildTransactionTile(WalletTransaction tx, bool isDark) {
    final displayTitle = tx.title
        .replaceAll('Indian TopPay Deposit', 'Deposit')
        .replaceAll('TopPay Deposit', 'Deposit')
        .replaceAll('📥 Indian TopPay', '📥 Deposit')
        .replaceAll('Indian TopPay', 'Deposit');

    final displayDescription = tx.description
        .replaceAll('TopPay ', '')
        .replaceAll('Indian ', '')
        .replaceAll('TopPay', '');

    final canQueryOrder =
        tx.referenceId != null && tx.referenceId!.isNotEmpty;

    return InkWell(
      onTap: canQueryOrder ? () => _queryOrderStatus(tx) : null,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppConstants.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? Colors.white10 : const Color(0xFFF1F5F9),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (tx.isCredit ? Colors.green : Colors.redAccent)
                    .withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                tx.isCredit
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                color: tx.isCredit ? Colors.green : Colors.redAccent,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    canQueryOrder
                        ? '$displayDescription • Tap to check status'
                        : displayDescription,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${tx.isCredit ? '+' : ''}${tx.points} Pts',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    color: tx.isCredit ? Colors.green : Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatDate(tx.timestamp),
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
