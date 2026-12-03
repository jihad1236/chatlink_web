import 'package:flutter/foundation.dart';
import '../../data/repositories/wallet_repository.dart';
import '../../domain/models/wallet_transaction.dart';

class WalletProvider extends ChangeNotifier {
  final WalletRepository _repository;

  int _pointsBalance = 500;
  double _dollarBalance = 5.00;
  DateTime? _lastDailyClaimDate;
  List<WalletTransaction> _transactions = [];
  bool _isLoading = false;

  static const int callRatePointsPerMinute = 100;
  static const double pointsToUsdRate = 0.01; // 100 points = $1.00 USD

  WalletProvider(this._repository) {
    _loadWallet();
  }

  int get pointsBalance => _pointsBalance;
  double get dollarBalance => _dollarBalance;
  String get dollarBalanceFormatted => '\$${_dollarBalance.toStringAsFixed(2)}';
  List<WalletTransaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  DateTime? get lastDailyClaimDate => _lastDailyClaimDate;

  /// Total minutes available to call at 100 pts/min
  int get availableCallMinutes => _pointsBalance ~/ callRatePointsPerMinute;

  /// Check if user has at least 1 minute of call balance (100 points)
  bool get canMakeCall => _pointsBalance >= callRatePointsPerMinute;

  bool get canClaimDaily {
    if (_lastDailyClaimDate == null) return true;
    final now = DateTime.now();
    return now.difference(_lastDailyClaimDate!).inHours >= 20;
  }

  String get timeUntilNextDailyClaim {
    if (_lastDailyClaimDate == null) return 'Ready to claim!';
    final now = DateTime.now();
    final difference = now.difference(_lastDailyClaimDate!);
    final remainingHours = 20 - difference.inHours;
    if (remainingHours <= 0) return 'Ready to claim!';
    return '$remainingHours hrs left';
  }

  Future<void> _loadWallet() async {
    _isLoading = true;
    notifyListeners();
    try {
      _pointsBalance = await _repository.getPointsBalance();
      _dollarBalance = await _repository.getDollarBalance();
      _transactions = await _repository.getTransactions();
      _lastDailyClaimDate = await _repository.getLastDailyClaimDate();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Signup Bonus: 500 points
  Future<void> awardSignupBonus() async {
    await _repository.grantSignupBonus();
    await _loadWallet();
  }

  /// Daily Earning: +10 Points
  Future<bool> claimDailyBonus() async {
    if (!canClaimDaily) return false;
    _isLoading = true;
    notifyListeners();
    try {
      final success = await _repository.claimDailyReward();
      if (success) {
        await _loadWallet();
      }
      return success;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Deposit Indian TopPay
  Future<bool> depositTopPay({
    required int points,
    required double inrAmount,
    required String paymentMethod,
    required String utrNumber,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final success = await _repository.depositViaTopPay(
        points: points,
        inrAmount: inrAmount,
        paymentMethod: paymentMethod,
        utrNumber: utrNumber,
      );
      if (success) {
        await _loadWallet();
      }
      return success;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Transfer Points to other user
  Future<bool> transferPoints({
    required String recipientName,
    required int points,
    String? note,
  }) async {
    if (points > _pointsBalance || points <= 0) return false;
    _isLoading = true;
    notifyListeners();
    try {
      final success = await _repository.transferPoints(
        recipientName: recipientName,
        points: points,
        note: note,
      );
      if (success) {
        await _loadWallet();
      }
      return success;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Convert points to dollar money ($ USD)
  Future<bool> convertPointsToDollars({required int points}) async {
    if (points > _pointsBalance || points <= 0) return false;
    _isLoading = true;
    notifyListeners();
    try {
      final success = await _repository.convertPointsToDollars(points: points);
      if (success) {
        await _loadWallet();
      }
      return success;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Withdraw INR via TopPay Payout
  Future<bool> withdrawViaTopPay({
    required int points,
    required double inrAmount,
    required String channel,
    required String orderNum,
  }) async {
    if (points > _pointsBalance || points <= 0) return false;
    _isLoading = true;
    notifyListeners();
    try {
      final success = await _repository.withdrawViaTopPay(
        points: points,
        inrAmount: inrAmount,
        channel: channel,
        orderNum: orderNum,
      );
      if (success) {
        await _loadWallet();
      }
      return success;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Deduct 100 points for a call minute (Audio Call / Video Call / Live Session)
  Future<bool> deductCallMinute({
    required String callType,
    required String participantName,
    required int durationMinutes,
  }) async {
    if (_pointsBalance < callRatePointsPerMinute) return false;
    final success = await _repository.deductPointsForCall(
      points: callRatePointsPerMinute,
      callType: callType,
      participantName: participantName,
      durationMinutes: durationMinutes,
    );
    if (success) {
      _pointsBalance -= callRatePointsPerMinute;
      _dollarBalance = _pointsBalance * pointsToUsdRate;
      _transactions = await _repository.getTransactions();
      notifyListeners();
    }
    return success;
  }
}
