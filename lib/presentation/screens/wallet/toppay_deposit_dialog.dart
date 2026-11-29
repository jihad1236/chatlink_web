import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../providers/wallet_provider.dart';

class TopPayDepositDialog extends StatefulWidget {
  const TopPayDepositDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (_) => const TopPayDepositDialog(),
    );
  }

  @override
  State<TopPayDepositDialog> createState() => _TopPayDepositDialogState();
}

class _TopPayDepositDialogState extends State<TopPayDepositDialog> {
  final List<Map<String, dynamic>> _packages = [
    {
      'points': 500,
      'inr': 450.0,
      'label': 'Starter Pack',
      'tag': 'Popular for Calls',
      'minutes': 5,
    },
    {
      'points': 1000,
      'inr': 850.0,
      'label': 'Value Pack',
      'tag': 'Best Seller (10 Mins)',
      'isPopular': true,
      'minutes': 10,
    },
    {
      'points': 2500,
      'inr': 1999.0,
      'label': 'Pro Matcher',
      'tag': '25 Mins HD Calls',
      'minutes': 25,
    },
    {
      'points': 5000,
      'inr': 3799.0,
      'label': 'Diamond VIP',
      'tag': '50 Mins + 500 Bonus',
      'minutes': 55,
    },
  ];

  int _selectedIndex = 1; // 1000 Points selected by default
  String _selectedPaymentMethod = 'UPI (GPay / PhonePe / Paytm)';
  bool _isProcessing = false;
  bool _isSuccess = false;
  String _generatedUtr = '';

  void _processTopPayDeposit() async {
    setState(() => _isProcessing = true);

    // Simulate secure banking handshake
    await Future.delayed(const Duration(milliseconds: 1400));
    final pkg = _packages[_selectedIndex];
    final randomUtr = 'DEP_${Random().nextInt(899999) + 100000}';

    if (!mounted) return;
    final wallet = context.read<WalletProvider>();
    final success = await wallet.depositTopPay(
      points: pkg['points'] as int,
      inrAmount: pkg['inr'] as double,
      paymentMethod: _selectedPaymentMethod,
      utrNumber: randomUtr,
    );

    if (!mounted) return;
    setState(() {
      _isProcessing = false;
      _isSuccess = success;
      _generatedUtr = randomUtr;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (_isSuccess) {
      final pkg = _packages[_selectedIndex];
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: isDark ? const Color(0xFF1B0F2A) : Colors.white,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: Colors.green,
                size: 54,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Payment Successful!',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              '+${pkg['points']} Points Credited to Your Wallet',
              style: const TextStyle(
                color: AppConstants.primaryPink,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.white10 : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildReceiptRow('Amount Paid:', '₹${pkg['inr']} INR'),
                  const SizedBox(height: 4),
                  _buildReceiptRow('Deposit UTR:', _generatedUtr),
                  const SizedBox(height: 4),
                  _buildReceiptRow(
                    'Payment Mode:',
                    _selectedPaymentMethod.split(' ').first,
                  ),
                  const SizedBox(height: 4),
                  _buildReceiptRow(
                    'Calling Talk Time:',
                    '≈ ${pkg['minutes']} mins (100 Pts/min)',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.primaryPink,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text(
                  'Start Calling & Enjoy',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final selectedPkg = _packages[_selectedIndex];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: isDark ? const Color(0xFF1B0F2A) : Colors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Dialog Header: Indian TopPay Branding
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00B0FF), Color(0xFF00E676)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.flash_on_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Text(
                                'Deposit with INR',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(
                                Icons.verified_rounded,
                                color: Colors.blueAccent,
                                size: 16,
                              ),
                            ],
                          ),
                          Text(
                            'Instant UPI & INR Points Deposit Gateway',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.white60 : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Rate Banner: 100 points = 1 min
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppConstants.primaryPink.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppConstants.primaryPink.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: AppConstants.primaryPink,
                        size: 16,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Calling Rate: 100 Points = 1 Minute of Voice / Video Call',
                          style: TextStyle(
                            color: AppConstants.primaryPink,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                const Text(
                  'Select Points Package',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 10),

                // Points Packages Grid / List
                ...List.generate(_packages.length, (index) {
                  final pkg = _packages[index];
                  final isSelected = _selectedIndex == index;
                  return InkWell(
                    onTap: () => setState(() => _selectedIndex = index),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppConstants.primaryPink.withValues(alpha: 0.12)
                            : (isDark
                                  ? const Color(0xFF241538)
                                  : const Color(0xFFF8FAFC)),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? AppConstants.primaryPink
                              : (isDark ? Colors.white12 : Colors.black12),
                          width: isSelected ? 1.8 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: isSelected
                                ? AppConstants.primaryPink
                                : Colors.grey,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${pkg['points']} Points',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${pkg['label']} • ${pkg['tag']}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? Colors.white60
                                      : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            '₹${pkg['inr']}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: isSelected
                                  ? AppConstants.primaryPink
                                  : (isDark ? Colors.white : Colors.black87),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 14),
                const Text(
                  'Choose Payment Method',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),

                // Payment Method Selector
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF241538)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark ? Colors.white12 : Colors.black12,
                    ),
                  ),
                  child: DropdownButton<String>(
                    value: _selectedPaymentMethod,
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    dropdownColor: isDark
                        ? const Color(0xFF241538)
                        : Colors.white,
                    items: const [
                      DropdownMenuItem(
                        value: 'UPI (GPay / PhonePe / Paytm)',
                        child: Row(
                          children: [
                            Icon(
                              Icons.qr_code_2_rounded,
                              color: Colors.blueAccent,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'UPI (GPay / PhonePe / Paytm)',
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'NetBanking (SBI / HDFC / ICICI / Axis)',
                        child: Row(
                          children: [
                            Icon(
                              Icons.account_balance_rounded,
                              color: Colors.green,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'NetBanking (SBI / HDFC / ICICI)',
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'RuPay / Debit & Credit Card',
                        child: Row(
                          children: [
                            Icon(
                              Icons.credit_card_rounded,
                              color: Colors.deepOrange,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'RuPay / Debit & Credit Card',
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedPaymentMethod = val);
                      }
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // Deposit Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _processTopPayDeposit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.primaryPink,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isProcessing
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Processing Deposit...',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            'Pay ₹${selectedPkg['inr']} & Deposit ${selectedPkg['points']} Pts',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
