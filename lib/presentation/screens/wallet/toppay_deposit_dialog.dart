import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_asset_icon.dart';
import '../../../data/services/toppay_service.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart';

class TopPayDepositDialog extends StatefulWidget {
  final TopPayService? topPayService;

  const TopPayDepositDialog({super.key, this.topPayService});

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
  static const double _customPointsPerInr = 1.2;
  static const double _minCustomInr = 50;
  static const double _maxCustomInr = 50000;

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

  final List<int> _quickCustomAmounts = [100, 300, 500, 1500, 3000];
  final TextEditingController _customAmountController = TextEditingController(
    text: '500',
  );

  static const String _fixedPaymentMethod = 'TopPay';

  late final TopPayService _topPayService;
  final TextEditingController _utrController = TextEditingController();

  int _selectedIndex = 1; // 1000 Points selected by default
  bool _isCustomMode = false;
  String? _amountError;
  String? _apiError;
  String? _statusMessage;
  bool _isProcessing = false;
  bool _isQuerying = false;
  bool _isSupplementing = false;
  bool _isSuccess = false;
  bool _walletCredited = false;
  String _generatedUtr = '';
  String _platOrderNum = '';
  String? _upiId;
  String? _payUrl;
  TopPayQueryResult? _queryResult;
  double _submittedInr = 0;
  int _submittedPoints = 0;
  int _submittedMinutes = 0;

  @override
  void initState() {
    super.initState();
    _topPayService = widget.topPayService ?? TopPayService();
  }

  @override
  void dispose() {
    _customAmountController.dispose();
    _utrController.dispose();
    super.dispose();
  }

  double get _activeInrAmount {
    if (!_isCustomMode) {
      return (_packages[_selectedIndex]['inr'] as num).toDouble();
    }
    return double.tryParse(_customAmountController.text.trim()) ?? 0.0;
  }

  int get _activePoints {
    if (!_isCustomMode) {
      return _packages[_selectedIndex]['points'] as int;
    }
    final inr = _activeInrAmount;
    if (inr <= 0) return 0;
    return (inr * _customPointsPerInr).round();
  }

  int get _activeMinutes {
    if (!_isCustomMode) {
      return _packages[_selectedIndex]['minutes'] as int;
    }
    return _activePoints ~/ WalletProvider.callRatePointsPerMinute;
  }

  String _formatInr(double amount) {
    if (amount == amount.roundToDouble()) {
      return amount.toStringAsFixed(0);
    }
    return amount.toStringAsFixed(2);
  }

  void _onCustomAmountChanged(String value) {
    final parsed = double.tryParse(value.trim());
    setState(() {
      if (value.trim().isEmpty) {
        _amountError = 'Please enter a deposit amount';
      } else if (parsed == null || parsed < _minCustomInr) {
        _amountError = 'Minimum deposit is ₹${_minCustomInr.toInt()}';
      } else if (parsed > _maxCustomInr) {
        _amountError = 'Maximum deposit is ₹${_maxCustomInr.toInt()}';
      } else {
        _amountError = null;
      }
    });
  }

  Future<void> _launchPayUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    try {
      await launchUrl(
        uri,
        mode: kIsWeb
            ? LaunchMode.platformDefault
            : LaunchMode.externalApplication,
        webOnlyWindowName: '_blank',
      );
    } catch (e) {
      debugPrint('Failed to launch payUrl: $e');
    }
  }

  Future<void> _processTopPayDeposit() async {
    final inrAmount = _activeInrAmount;
    final points = _activePoints;
    final minutes = _activeMinutes;

    if (_isCustomMode) {
      if (inrAmount < _minCustomInr || inrAmount > _maxCustomInr) {
        setState(() {
          _amountError =
              'Enter an amount between ₹${_minCustomInr.toInt()} and ₹${_maxCustomInr.toInt()}';
        });
        return;
      }
    }

    setState(() {
      _amountError = null;
      _apiError = null;
      _isProcessing = true;
    });

    try {
      final order = await _topPayService.createPayOrder(orderAmount: inrAmount);

      if (!mounted) return;
      AuthProvider? authProvider;
      try {
        authProvider = context.read<AuthProvider>();
      } catch (_) {}

      await _topPayService.savePayinRecord(
        order: order,
        inrAmount: inrAmount,
        points: points,
        minutes: minutes,
        user: authProvider?.currentUser,
        walletCredited: false,
      );

      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _isSuccess = true;
        _walletCredited = false;
        _generatedUtr = order.orderNum;
        _platOrderNum = order.platOrderNum;
        _upiId = order.upi;
        _payUrl = order.payUrl;
        _submittedInr = inrAmount;
        _submittedPoints = points;
        _submittedMinutes = minutes;
      });

      await _launchPayUrl(order.payUrl);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _apiError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _checkPaymentStatus() async {
    if (_generatedUtr.isEmpty) return;
    setState(() {
      _isQuerying = true;
      _apiError = null;
      _statusMessage = null;
    });

    try {
      final query = await _topPayService.queryPayOrder(orderNum: _generatedUtr);
      if (!mounted) return;

      AuthProvider? authProvider;
      try {
        authProvider = context.read<AuthProvider>();
      } catch (_) {}

      bool newlyCredited = false;
      if (query.isSuccess && !_walletCredited) {
        final wallet = context.read<WalletProvider>();
        await wallet.depositTopPay(
          points: _submittedPoints,
          inrAmount: _submittedInr,
          paymentMethod: _fixedPaymentMethod,
          utrNumber: _generatedUtr,
        );
        newlyCredited = true;
      }

      await _topPayService.updatePayinStatus(
        query: query,
        userId: authProvider?.currentUser?.id,
        walletCredited: newlyCredited ? true : _walletCredited,
      );

      if (!mounted) return;
      setState(() {
        _isQuerying = false;
        _queryResult = query;
        if (newlyCredited) _walletCredited = true;
        _statusMessage = query.isSuccess
            ? 'Payment confirmed! +$_submittedPoints Points credited.'
            : 'Current status: ${query.statusLabel} (${query.status})';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isQuerying = false;
        _apiError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _submitUtrSupplement() async {
    final utr = _utrController.text.trim();
    if (utr.length < 6 || utr.length > 64) {
      setState(() => _apiError = 'UTR must be between 6 and 64 characters');
      return;
    }

    setState(() {
      _isSupplementing = true;
      _apiError = null;
      _statusMessage = null;
    });

    try {
      final msg = await _topPayService.supplementPayOrder(
        orderNum: _generatedUtr,
        utr: utr,
      );
      if (!mounted) return;

      AuthProvider? authProvider;
      try {
        authProvider = context.read<AuthProvider>();
      } catch (_) {}

      await _topPayService.updatePayinSupplement(
        orderNum: _generatedUtr,
        utr: utr,
        userId: authProvider?.currentUser?.id,
      );

      if (!mounted) return;
      setState(() {
        _isSupplementing = false;
        _statusMessage = 'UTR submitted: $msg';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSupplementing = false;
        _apiError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (_isSuccess) {
      return _buildSuccessDialog(context, isDark);
    }

    final activeInr = _activeInrAmount;
    final activePoints = _activePoints;
    final canSubmit =
        !_isProcessing &&
        (!_isCustomMode || _amountError == null && activeInr >= _minCustomInr);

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
                // Dialog Header
                Row(
                  children: [
                    Image.asset(
                      "assets/icons/toppay.png",
                      width: 40,
                      height: 40,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Flexible(
                                child: Text(
                                  'Deposit with INR',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              SizedBox(width: 6),
                              AppAssetIcon(AppIcons.verify, size: 16),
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
                const SizedBox(height: 16),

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

                // Mode Switcher: Quick Packages vs Custom Amount
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF241538)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildModeTab(
                          label: 'Quick Packages',
                          icon: Icons.bolt_rounded,
                          isSelected: !_isCustomMode,
                          isDark: isDark,
                          onTap: () => setState(() {
                            _isCustomMode = false;
                            _amountError = null;
                          }),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _buildModeTab(
                          label: 'Custom Amount',
                          icon: Icons.edit_rounded,
                          isSelected: _isCustomMode,
                          isDark: isDark,
                          onTap: () => setState(() {
                            _isCustomMode = true;
                            _onCustomAmountChanged(
                              _customAmountController.text,
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                if (!_isCustomMode) ...[
                  const Text(
                    'Select Points Package',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 10),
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
                            Expanded(
                              child: Column(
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
                            ),
                            Text(
                              '₹${_formatInr((pkg['inr'] as num).toDouble())}',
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
                ] else ...[
                  const Text(
                    'Enter Deposit Amount (INR)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _customAmountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: _onCustomAmountChanged,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                    decoration: InputDecoration(
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(left: 14, right: 6),
                        child: Text(
                          '₹',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppConstants.primaryPink,
                          ),
                        ),
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 0,
                        minHeight: 0,
                      ),
                      hintText: 'Enter amount (₹50 - ₹50,000)',
                      hintStyle: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                        color: isDark ? Colors.white38 : Colors.black38,
                      ),
                      errorText: _amountError,
                      filled: true,
                      fillColor: isDark
                          ? const Color(0xFF241538)
                          : const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: isDark ? Colors.white12 : Colors.black12,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: isDark ? Colors.white12 : Colors.black12,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppConstants.primaryPink,
                          width: 1.8,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _quickCustomAmounts
                        .map((amt) {
                          final isSelected =
                              _customAmountController.text.trim() == '$amt';
                          return InkWell(
                            onTap: () {
                              _customAmountController.text = '$amt';
                              _customAmountController
                                  .selection = TextSelection.fromPosition(
                                TextPosition(
                                  offset: _customAmountController.text.length,
                                ),
                              );
                              _onCustomAmountChanged('$amt');
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppConstants.primaryPink.withValues(
                                        alpha: 0.16,
                                      )
                                    : (isDark
                                          ? const Color(0xFF241538)
                                          : const Color(0xFFF1F5F9)),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? AppConstants.primaryPink
                                      : (isDark
                                            ? Colors.white12
                                            : Colors.black12),
                                ),
                              ),
                              child: Text(
                                '₹$amt',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? AppConstants.primaryPink
                                      : (isDark
                                            ? Colors.white70
                                            : Colors.black87),
                                ),
                              ),
                            ),
                          );
                        })
                        .toList(growable: false),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF241538)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppConstants.primaryPink.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Points Credited',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                            Text(
                              '+$activePoints Points',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: AppConstants.primaryPink,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Estimated Talk Time',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                            Text(
                              '≈ $_activeMinutes mins (₹1 = $_customPointsPerInr Pts)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 14),
                const Text(
                  'Payment Gateway',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),

                // Fixed TopPay Payment System (no other options)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF241538)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppConstants.primaryPink.withValues(alpha: 0.45),
                      width: 1.4,
                    ),
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        "assets/icons/toppay.png",
                        width: 40,
                        height: 40,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'TopPay Payment System',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              'Instant UPI & Checkout Gateway',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? Colors.white60 : Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'FIXED',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_apiError != null) ...[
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
                            _apiError!,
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
                const SizedBox(height: 20),

                // Deposit Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: canSubmit ? _processTopPayDeposit : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.primaryPink,
                      disabledBackgroundColor: AppConstants.primaryPink
                          .withValues(alpha: 0.4),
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
                            'Pay ₹${_formatInr(activeInr)} & Deposit $activePoints Pts',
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

  Widget _buildModeTab({
    required String label,
    required IconData icon,
    required bool isSelected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? const Color(0xFF341E4E) : Colors.white)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected
                  ? AppConstants.primaryPink
                  : (isDark ? Colors.white54 : Colors.black54),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSelected
                      ? AppConstants.primaryPink
                      : (isDark ? Colors.white60 : Colors.black54),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessDialog(BuildContext context, bool isDark) {
    final statusText = _queryResult != null
        ? '${_queryResult!.statusLabel} (${_queryResult!.status})'
        : 'Created (10)';

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: isDark ? const Color(0xFF1B0F2A) : Colors.white,
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _walletCredited
                    ? Icons.verified_rounded
                    : Icons.check_circle_rounded,
                color: Colors.green,
                size: 54,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _walletCredited ? 'Payment Confirmed!' : 'Payment Initiated!',
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              _walletCredited
                  ? '+$_submittedPoints Points Credited to Wallet'
                  : 'Complete payment on TopPay for +$_submittedPoints Points',
              textAlign: TextAlign.center,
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
                  _buildReceiptRow(
                    'Amount:',
                    '₹${_formatInr(_submittedInr)} INR',
                  ),
                  const SizedBox(height: 6),
                  _buildReceiptRow(
                    'Order ID:',
                    _generatedUtr,
                    copyLabel: 'Order ID',
                  ),
                  if (_platOrderNum.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    _buildReceiptRow(
                      'Platform Order:',
                      _platOrderNum,
                      copyLabel: 'Platform Order No.',
                    ),
                  ],
                  if (_upiId != null && _upiId!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    _buildReceiptRow(
                      'UPI ID:',
                      _upiId!,
                      copyLabel: 'UPI ID',
                      highlight: true,
                    ),
                  ],
                  const SizedBox(height: 6),
                  _buildReceiptRow('Status:', statusText),
                  const SizedBox(height: 6),
                  _buildReceiptRow('Payment Gateway:', _fixedPaymentMethod),
                  const SizedBox(height: 6),
                  _buildReceiptRow(
                    'Calling Talk Time:',
                    '≈ $_submittedMinutes mins (100 Pts/min)',
                  ),
                ],
              ),
            ),
            if (_statusMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                _statusMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.green,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            if (_apiError != null) ...[
              const SizedBox(height: 10),
              Text(
                _apiError!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            const SizedBox(height: 14),
            if (_payUrl != null && _payUrl!.isNotEmpty) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _launchPayUrl(_payUrl!),
                  icon: const Icon(
                    Icons.open_in_new_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  label: const Text(
                    'Open TopPay Payment Page',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryPink,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white10 : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.link_rounded,
                      size: 14,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _payUrl!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    InkWell(
                      onTap: () => _copyToClipboard('Payment Link', _payUrl!),
                      borderRadius: BorderRadius.circular(6),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.copy_rounded,
                          size: 15,
                          color: AppConstants.primaryPink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _isQuerying ? null : _checkPaymentStatus,
                icon: _isQuerying
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  _isQuerying ? 'Checking Status...' : 'Check Payment Status',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // UTR Supplement Section
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _utrController,
                    style: const TextStyle(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'Enter 12-digit UTR (if paid)',
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isSupplementing ? null : _submitUtrSupplement,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00B0FF),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    _isSupplementing ? '...' : 'Submit UTR',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Done',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _copyToClipboard(String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied: $value'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildReceiptRow(
    String title,
    String value, {
    String? copyLabel,
    bool highlight = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(width: 8),
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: highlight ? AppConstants.primaryPink : null,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (copyLabel != null) ...[
                const SizedBox(width: 4),
                InkWell(
                  onTap: () => _copyToClipboard(copyLabel, value),
                  borderRadius: BorderRadius.circular(6),
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(
                      Icons.copy_rounded,
                      size: 14,
                      color: AppConstants.primaryPink,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
