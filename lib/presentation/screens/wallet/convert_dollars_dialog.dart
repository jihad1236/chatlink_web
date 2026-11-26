import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/wallet_provider.dart';

class ConvertDollarsDialog extends StatefulWidget {
  const ConvertDollarsDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (_) => const ConvertDollarsDialog(),
    );
  }

  @override
  State<ConvertDollarsDialog> createState() => _ConvertDollarsDialogState();
}

class _ConvertDollarsDialogState extends State<ConvertDollarsDialog> {
  final TextEditingController _pointsController = TextEditingController(text: '500');
  final TextEditingController _accountController = TextEditingController(text: 'user@heartlink.app');
  String _selectedPayoutMethod = 'PayPal USD Cashout';
  bool _isProcessing = false;
  double _calculatedDollars = 5.00;

  @override
  void initState() {
    super.initState();
    _pointsController.addListener(_recalc);
  }

  void _recalc() {
    final pts = int.tryParse(_pointsController.text) ?? 0;
    setState(() {
      _calculatedDollars = pts * WalletProvider.pointsToUsdRate;
    });
  }

  @override
  void dispose() {
    _pointsController.dispose();
    _accountController.dispose();
    super.dispose();
  }

  void _handleConvert() async {
    final wallet = context.read<WalletProvider>();
    final pts = int.tryParse(_pointsController.text) ?? 0;

    if (pts <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid points amount')),
      );
      return;
    }

    if (pts > wallet.pointsBalance) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cannot convert more than available balance (${wallet.pointsBalance} Pts)!')),
      );
      return;
    }

    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(milliseconds: 700));

    final success = await wallet.convertPointsToDollars(points: pts);
    if (!mounted) return;
    setState(() => _isProcessing = false);

    if (success) {
      Navigator.pop(context);
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.green, size: 28),
              SizedBox(width: 8),
              Text('Points Converted!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Successfully converted $pts Points into \$${_calculatedDollars.toStringAsFixed(2)} USD.',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Destination: $_selectedPayoutMethod\nAccount: ${_accountController.text.trim()}\nStatus: Instant Processing',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryPink),
              child: const Text('Great!', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final wallet = context.watch<WalletProvider>();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: isDark ? const Color(0xFF1B0F2A) : Colors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.currency_exchange_rounded, color: Color(0xFF00E676), size: 24),
                      SizedBox(width: 8),
                      Text('Convert to Dollar (\$)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Convert earned loyalty points into real US Dollar value cashout.',
                style: TextStyle(fontSize: 12, color: isDark ? Colors.white60 : Colors.black54),
              ),
              const SizedBox(height: 16),

              // Rate Box
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF00E676).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF00E676).withValues(alpha: 0.3)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Guaranteed Exchange Rate:', style: TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.bold)),
                    Text('100 Pts = \$1.00 USD', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF00C853))),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Points to Convert Field
              TextField(
                controller: _pointsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Points to Convert',
                  prefixIcon: const Icon(Icons.monetization_on_outlined, size: 18, color: Colors.amber),
                  suffixText: 'Pts',
                  helperText: 'Available: ${wallet.pointsBalance} Points (${wallet.dollarBalanceFormatted})',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
              ),
              const SizedBox(height: 14),

              // Realtime Converted Value Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1B3B2B), Color(0xFF0B2117)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF00E676).withValues(alpha: 0.5)),
                ),
                child: Column(
                  children: [
                    const Text('YOU WILL RECEIVE', style: TextStyle(color: Colors.white70, fontSize: 10, letterSpacing: 1.2)),
                    const SizedBox(height: 4),
                    Text(
                      '\$${_calculatedDollars.toStringAsFixed(2)} USD',
                      style: const TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.w900, fontSize: 26),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              const Text('Payout Destination', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF241538) : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                ),
                child: DropdownButton<String>(
                  value: _selectedPayoutMethod,
                  isExpanded: true,
                  underline: const SizedBox.shrink(),
                  dropdownColor: isDark ? const Color(0xFF241538) : Colors.white,
                  items: const [
                    DropdownMenuItem(value: 'PayPal USD Cashout', child: Text('PayPal USD Cashout', style: TextStyle(fontSize: 12))),
                    DropdownMenuItem(value: 'International Bank Wire', child: Text('International Bank Wire Transfer', style: TextStyle(fontSize: 12))),
                    DropdownMenuItem(value: 'UPI / Indian Rupee Equivalent', child: Text('UPI / Indian Rupee Direct Payout', style: TextStyle(fontSize: 12))),
                    DropdownMenuItem(value: 'Stripe Direct Cashout', child: Text('Stripe Direct Cashout', style: TextStyle(fontSize: 12))),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedPayoutMethod = val);
                  },
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _accountController,
                decoration: InputDecoration(
                  labelText: 'Account / Email / UPI ID',
                  prefixIcon: const Icon(Icons.account_circle_outlined, size: 18),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _handleConvert,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C853),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          'Convert to \$${_calculatedDollars.toStringAsFixed(2)} USD',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
