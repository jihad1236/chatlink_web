import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/optimized_image.dart';
import '../../providers/wallet_provider.dart';
import '../wallet/toppay_deposit_dialog.dart';

class LiveStreamScreen extends StatefulWidget {
  final String hostName;
  final String hostAvatar;
  final String streamTitle;

  const LiveStreamScreen({
    super.key,
    required this.hostName,
    required this.hostAvatar,
    required this.streamTitle,
  });

  @override
  State<LiveStreamScreen> createState() => _LiveStreamScreenState();
}

class _LiveStreamScreenState extends State<LiveStreamScreen> {
  Timer? _sessionTimer;
  int _secondsElapsed = 0;
  int _totalDeductedPoints = 0;
  final List<String> _comments = [
    'Hey everyone! Welcome to my HeartLink live session ❤️',
    'So excited to talk about dating safety and travel stories!',
    'Hello from Delhi!',
    'Your profile is amazing ✨',
    'Sending good vibes! 🌸',
  ];
  final TextEditingController _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _deductMinute();
      _startSessionTimer();
    });
  }

  void _startSessionTimer() {
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _secondsElapsed++;
      });

      // Deduct 100 points every 60 seconds
      if (_secondsElapsed % 60 == 0) {
        _deductMinute();
      }
    });
  }

  void _deductMinute() async {
    final wallet = context.read<WalletProvider>();
    if (!wallet.canMakeCall) {
      _handleOutofPoints();
      return;
    }

    final success = await wallet.deductCallMinute(
      callType: 'Live Video Session',
      participantName: widget.hostName,
      durationMinutes: (_secondsElapsed ~/ 60) + 1,
    );

    if (success) {
      setState(() {
        _totalDeductedPoints += WalletProvider.callRatePointsPerMinute;
      });
    } else {
      _handleOutofPoints();
    }
  }

  void _handleOutofPoints() {
    _sessionTimer?.cancel();
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.tv_off_rounded, color: Colors.orangeAccent, size: 28),
            SizedBox(width: 8),
            Text('Session Ended', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your wallet points reached 0! Live Sessions require 100 Points per minute to stream.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orangeAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Live watched: ${_formatDuration(_secondsElapsed)}\nPoints spent: $_totalDeductedPoints Pts',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Exit Live'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
              TopPayDepositDialog.show(context);
            },
            icon: const Icon(Icons.account_balance_wallet_rounded, size: 16, color: Colors.white),
            label: const Text('TopPay Deposit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryPink),
          ),
        ],
      ),
    );
  }

  void _sendGift(String giftName, int pointsCost) async {
    final wallet = context.read<WalletProvider>();
    if (wallet.pointsBalance < pointsCost) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Not enough points to send $giftName ($pointsCost Pts). Deposit via TopPay!'),
          action: SnackBarAction(label: 'Deposit', onPressed: () => TopPayDepositDialog.show(context)),
        ),
      );
      return;
    }

    final success = await wallet.transferPoints(
      recipientName: widget.hostName,
      points: pointsCost,
      note: 'Live Gift: $giftName',
    );

    if (success && mounted) {
      setState(() {
        _comments.add('🎁 You sent $giftName to ${widget.hostName} ($pointsCost Pts)!');
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sent $giftName ($pointsCost Pts) to ${widget.hostName}!'),
          backgroundColor: AppConstants.primaryPink,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Host Video simulation
          OptimizedImage(
            imagePath: widget.hostAvatar,
            fit: BoxFit.cover,
            cacheWidth: 800,
          ),

          // Gradient Overlay
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.65),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.9),
                  ],
                  stops: const [0.0, 0.4, 1.0],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // Top Header: Host info, live badge, wallet points
          Positioned(
            top: MediaQuery.paddingOf(context).top + 14,
            left: 14,
            right: 14,
            child: Row(
              children: [
                // Host pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(
                    children: [
                      ClipOval(
                        child: OptimizedImage(
                          imagePath: widget.hostAvatar,
                          width: 28,
                          height: 28,
                          fit: BoxFit.cover,
                          cacheWidth: 80,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.hostName,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          Text(
                            '1.2k watching • ${_formatDuration(_secondsElapsed)}',
                            style: const TextStyle(color: Colors.white70, fontSize: 10),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                // Rate & Wallet Balance Pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.amber),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.monetization_on_rounded, color: Colors.amber, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        '${wallet.pointsBalance} Pts',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Exit Live Button
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white, size: 26),
                  onPressed: () {
                    _sessionTimer?.cancel();
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),

          // Live Stream Title
          Positioned(
            top: MediaQuery.paddingOf(context).top + 70,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                gradient: AppConstants.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'LIVE • 100 Pts / Min • ${widget.streamTitle}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
              ),
            ),
          ),

          // Live Chat Stream & Gifts Panel
          Positioned(
            bottom: 80,
            left: 14,
            right: 14,
            child: SizedBox(
              height: 180,
              child: ListView.builder(
                itemCount: _comments.length,
                itemBuilder: (context, index) {
                  final c = _comments[index];
                  final isGift = c.contains('🎁');
                  return Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: isGift
                          ? AppConstants.primaryPink.withValues(alpha: 0.35)
                          : Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                      border: isGift ? Border.all(color: AppConstants.primaryPink) : null,
                    ),
                    child: Text(
                      c,
                      style: TextStyle(
                        color: isGift ? Colors.amberAccent : Colors.white,
                        fontSize: 12,
                        fontWeight: isGift ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Bottom Bar: Gift Buttons & Chat Input
          Positioned(
            bottom: 16,
            left: 14,
            right: 14,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Comment in live...',
                      hintStyle: const TextStyle(color: Colors.white54, fontSize: 13),
                      filled: true,
                      fillColor: Colors.black54,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.send_rounded, color: AppConstants.primaryPink, size: 18),
                        onPressed: () {
                          final text = _commentController.text.trim();
                          if (text.isEmpty) return;
                          setState(() => _comments.add('You: $text'));
                          _commentController.clear();
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Gift Heart (10 Pts)
                _buildGiftButton(
                  icon: Icons.favorite_rounded,
                  color: Colors.pinkAccent,
                  label: '10 Pts',
                  onTap: () => _sendGift('Heart Gift', 10),
                ),
                const SizedBox(width: 6),
                // Gift Rose / Diamond (50 Pts)
                _buildGiftButton(
                  icon: Icons.diamond_rounded,
                  color: Colors.cyanAccent,
                  label: '50 Pts',
                  onTap: () => _sendGift('Diamond Sparkle', 50),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGiftButton({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.6)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
