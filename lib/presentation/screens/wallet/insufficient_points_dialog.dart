import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/wallet_provider.dart';
import 'toppay_deposit_dialog.dart';

class InsufficientPointsDialog extends StatelessWidget {
  final String featureName; // e.g. "Voice Call", "Video Call", "Live Session"

  const InsufficientPointsDialog({
    super.key,
    this.featureName = 'Voice / Video Call',
  });

  static Future<void> show(BuildContext context, {String featureName = 'Voice / Video Call'}) {
    return showDialog(
      context: context,
      builder: (_) => InsufficientPointsDialog(featureName: featureName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final wallet = context.watch<WalletProvider>();

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      backgroundColor: isDark ? const Color(0xFF1B0F2A) : Colors.white,
      title: const Row(
        children: [
          Icon(Icons.monetization_on_rounded, color: Colors.amber, size: 28),
          SizedBox(width: 10),
          Text('Points Required', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$featureName requires 100 Points per minute (100 Pts = 1 Min).',
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF27153D) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Your Balance:', style: TextStyle(fontSize: 13, color: Colors.grey)),
                Text(
                  '${wallet.pointsBalance} Points (${wallet.dollarBalanceFormatted})',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (wallet.canClaimDaily)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.card_giftcard_rounded, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('You have +10 Daily Bonus ready to claim!', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                  TextButton(
                    onPressed: () {
                      wallet.claimDailyBonus();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Claimed +10 Points!')),
                      );
                    },
                    child: const Text('Claim'),
                  ),
                ],
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton.icon(
          onPressed: () {
            Navigator.pop(context);
            TopPayDepositDialog.show(context);
          },
          icon: const Icon(Icons.flash_on_rounded, size: 16, color: Colors.white),
          label: const Text('TopPay Deposit (₹)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppConstants.primaryPink,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }
}
