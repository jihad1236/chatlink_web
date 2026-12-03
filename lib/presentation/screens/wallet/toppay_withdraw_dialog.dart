import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/services/toppay_service.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart';

class TopPayWithdrawDialog extends StatefulWidget {
  final TopPayService? topPayService;

  const TopPayWithdrawDialog({super.key, this.topPayService});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (_) => const TopPayWithdrawDialog(),
    );
  }

  @override
  State<TopPayWithdrawDialog> createState() => _TopPayWithdrawDialogState();
}

class _TopPayWithdrawDialogState extends State<TopPayWithdrawDialog> {
  static final RegExp _amountRegex = RegExp(r'^\d+(\.\d{1,2})?$');
  static final RegExp _ifscRegex = RegExp(r'^[A-Z]{4}[A-Z0-9]{7}$');
  static final RegExp _upiRegex = RegExp(r'^[a-zA-Z0-9.\-_]{2,}@[a-zA-Z]{2,}$');

  late final TopPayService _topPayService;

  final TextEditingController _amountController =
      TextEditingController(text: '100');
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _upiController = TextEditingController();
  final TextEditingController _ifscController = TextEditingController();
  final TextEditingController _accountController = TextEditingController();

  String _payType = '2'; // "2" = UPI, "1" = Bank Account
  bool _isProcessing = false;
  bool _isQuerying = false;
  String? _error;

  TopPayPayoutResult? _payoutResult;
  TopPayQueryResult? _queryResult;
  double _submittedAmount = 0;
  int _submittedPoints = 0;

  @override
  void initState() {
    super.initState();
    _topPayService = widget.topPayService ?? TopPayService();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _nameController.dispose();
    _upiController.dispose();
    _ifscController.dispose();
    _accountController.dispose();
    super.dispose();
  }

  Future<void> _submitPayout() async {
    final amountText = _amountController.text.trim();
    final name = _nameController.text.trim();
    final upi = _upiController.text.trim();
    final ifsc = _ifscController.text.trim().toUpperCase();
    final account = _accountController.text.trim();

    if (!_amountRegex.hasMatch(amountText)) {
      setState(() => _error = 'Enter a valid INR amount (up to 2 decimals)');
      return;
    }
    final amount = double.tryParse(amountText) ?? 0;
    if (amount < 10) {
      setState(() => _error = 'Minimum withdrawal is ₹10 INR');
      return;
    }
    if (name.isEmpty || name.length > 120) {
      setState(() => _error = 'Enter beneficiary name (1–120 characters)');
      return;
    }
    if (_payType == '2' && !_upiRegex.hasMatch(upi)) {
      setState(() => _error = 'Enter a valid UPI ID (e.g. rahul@ybl)');
      return;
    }
    if (_payType == '1') {
      if (!_ifscRegex.hasMatch(ifsc)) {
        setState(() => _error = 'Enter a valid 11-char IFSC (e.g. SBIN0001234)');
        return;
      }
      if (account.length < 4 || account.length > 40) {
        setState(() => _error = 'Bank account must be 4–40 characters');
        return;
      }
    }

    final wallet = context.read<WalletProvider>();
    final pointsNeeded = amount.round();
    if (pointsNeeded > wallet.pointsBalance) {
      setState(
        () => _error =
            'Insufficient points! Need $pointsNeeded Pts (Available: ${wallet.pointsBalance} Pts)',
      );
      return;
    }

    setState(() {
      _error = null;
      _isProcessing = true;
    });

    try {
      final result = await _topPayService.createPayoutOrder(
        orderAmount: amount,
        payType: _payType,
        bankUsername: name,
        bankCode: _payType == '1' ? ifsc : null,
        bankAccount: _payType == '1' ? account : null,
        upi: _payType == '2' ? upi : null,
      );

      if (!mounted) return;
      AuthProvider? authProvider;
      try {
        authProvider = context.read<AuthProvider>();
      } catch (_) {}

      await _topPayService.savePayoutRecord(
        payout: result,
        inrAmount: amount,
        pointsDeducted: pointsNeeded,
        payType: _payType,
        bankUsername: name,
        bankCode: _payType == '1' ? ifsc : null,
        bankAccount: _payType == '1' ? account : null,
        upi: _payType == '2' ? upi : null,
        user: authProvider?.currentUser,
      );

      if (!mounted) return;
      await wallet.withdrawViaTopPay(
        points: pointsNeeded,
        inrAmount: amount,
        channel: _payType == '1' ? 'Bank' : 'UPI',
        orderNum: result.orderNum,
      );

      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _payoutResult = result;
        _submittedAmount = amount;
        _submittedPoints = pointsNeeded;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _checkPayoutStatus() async {
    final orderNum = _payoutResult?.orderNum;
    if (orderNum == null || orderNum.isEmpty) return;

    setState(() {
      _isQuerying = true;
      _error = null;
    });

    try {
      final query = await _topPayService.queryPayoutOrder(orderNum: orderNum);
      if (!mounted) return;
      AuthProvider? authProvider;
      try {
        authProvider = context.read<AuthProvider>();
      } catch (_) {}

      await _topPayService.updatePayoutStatus(
        query: query,
        userId: authProvider?.currentUser?.id,
      );

      if (!mounted) return;
      setState(() {
        _isQuerying = false;
        _queryResult = query;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isQuerying = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final wallet = context.watch<WalletProvider>();

    if (_payoutResult != null) {
      return _buildSuccessDialog(context, isDark);
    }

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
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7C4DFF), Color(0xFFFF4081)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Withdraw INR (TopPay)',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'Available: ${wallet.pointsBalance} Pts (1 Pt = ₹1)',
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
                const SizedBox(height: 16),

                // Payout Channel Switcher: UPI vs Bank Account
                Row(
                  children: [
                    Expanded(
                      child: _buildChannelChip(
                        label: 'UPI VPA',
                        icon: Icons.qr_code_rounded,
                        selected: _payType == '2',
                        isDark: isDark,
                        onTap: () => setState(() {
                          _payType = '2';
                          _error = null;
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildChannelChip(
                        label: 'Bank Account',
                        icon: Icons.account_balance_rounded,
                        selected: _payType == '1',
                        isDark: isDark,
                        onTap: () => setState(() {
                          _payType = '1';
                          _error = null;
                        }),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Withdrawal Amount (INR)',
                    prefixText: '₹ ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Beneficiary Full Name',
                    hintText: 'e.g. Rahul Sharma',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                if (_payType == '2') ...[
                  TextField(
                    controller: _upiController,
                    decoration: InputDecoration(
                      labelText: 'UPI VPA Address',
                      hintText: 'e.g. rahul@ybl',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ] else ...[
                  TextField(
                    controller: _ifscController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      labelText: 'IFSC Code (11 chars)',
                      hintText: 'e.g. SBIN0001234',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _accountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Bank Account Number',
                      hintText: 'Enter 4–40 digit account number',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],

                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.red.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: Colors.red,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _error!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _submitPayout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.primaryPink,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Withdraw via TopPay (${_payType == '1' ? 'Bank' : 'UPI'})',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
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

  Widget _buildChannelChip({
    required String label,
    required IconData icon,
    required bool selected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppConstants.primaryPink.withValues(alpha: 0.14)
              : (isDark ? const Color(0xFF241538) : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppConstants.primaryPink
                : (isDark ? Colors.white12 : Colors.black12),
            width: selected ? 1.6 : 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? AppConstants.primaryPink : Colors.grey,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: selected
                    ? AppConstants.primaryPink
                    : (isDark ? Colors.white70 : Colors.black87),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessDialog(BuildContext context, bool isDark) {
    final result = _payoutResult!;
    final statusText = _queryResult?.statusLabel ?? 'Created (10)';

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: isDark ? const Color(0xFF1B0F2A) : Colors.white,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_rounded, color: Colors.green, size: 52),
          const SizedBox(height: 12),
          const Text(
            'Payout Submitted!',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
          ),
          const SizedBox(height: 6),
          Text(
            '₹${_submittedAmount.toStringAsFixed(2)} INR (-$_submittedPoints Pts)',
            style: const TextStyle(
              color: AppConstants.primaryPink,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? Colors.white10 : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _row('Order ID', result.orderNum),
                const SizedBox(height: 4),
                _row('Platform ID', result.platOrderNum),
                const SizedBox(height: 4),
                _row('Channel', _payType == '1' ? 'Bank Account' : 'UPI'),
                const SizedBox(height: 4),
                _row('Status', statusText),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isQuerying ? null : _checkPayoutStatus,
              icon: _isQuerying
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.refresh_rounded,
                      color: Colors.white, size: 18),
              label: Text(
                _isQuerying ? 'Checking...' : 'Check Payout Status',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryPink,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String k, String v) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(k, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Flexible(
          child: Text(
            v,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
