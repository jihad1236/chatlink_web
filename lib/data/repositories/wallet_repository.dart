import '../../domain/models/wallet_transaction.dart';

abstract class WalletRepository {
  Future<int> getPointsBalance();
  Future<double> getDollarBalance();
  Future<List<WalletTransaction>> getTransactions();
  Future<bool> depositViaTopPay({
    required int points,
    required double inrAmount,
    required String paymentMethod,
    required String utrNumber,
  });
  Future<bool> transferPoints({
    required String recipientName,
    required int points,
    String? note,
  });
  Future<bool> convertPointsToDollars({required int points});
  Future<bool> withdrawViaTopPay({
    required int points,
    required double inrAmount,
    required String channel,
    required String orderNum,
  });
  Future<bool> claimDailyReward();
  Future<bool> deductPointsForCall({
    required int points,
    required String callType,
    required String participantName,
    required int durationMinutes,
  });
  Future<DateTime?> getLastDailyClaimDate();
  Future<void> grantSignupBonus();
  Future<void> resetForTesting();
}

class MockWalletRepository implements WalletRepository {
  int _pointsBalance = 500; // Initial 500 Welcome Bonus Points
  double _dollarBalance = 5.00; // Initial 500 pts = $5.00 USD value
  DateTime? _lastDailyClaimDate;
  final List<WalletTransaction> _transactions = [];

  MockWalletRepository() {
    _initDefaults();
  }

  void _initDefaults() {
    _transactions.clear();
    _transactions.add(
      WalletTransaction(
        id: 'tx_signup_welcome',
        title: '🎉 Welcome Signup Bonus',
        description: 'New account starter pack for video calling & chats',
        points: 500,
        dollarAmount: 5.00,
        type: TransactionType.signupBonus,
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        status: 'Completed',
      ),
    );
  }

  @override
  Future<int> getPointsBalance() async => _pointsBalance;

  @override
  Future<double> getDollarBalance() async => _dollarBalance;

  @override
  Future<List<WalletTransaction>> getTransactions() async =>
      List.unmodifiable(_transactions);

  @override
  Future<DateTime?> getLastDailyClaimDate() async => _lastDailyClaimDate;

  @override
  Future<void> grantSignupBonus() async {
    _pointsBalance += 500;
    _dollarBalance = _pointsBalance * 0.01;
    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: '🎉 Welcome Signup Bonus',
        description: 'Instant 500 points credited for creating an account',
        points: 500,
        dollarAmount: 5.00,
        type: TransactionType.signupBonus,
        timestamp: DateTime.now(),
        status: 'Completed',
      ),
    );
  }

  @override
  Future<bool> claimDailyReward() async {
    final now = DateTime.now();
    if (_lastDailyClaimDate != null) {
      final difference = now.difference(_lastDailyClaimDate!);
      if (difference.inHours < 20) {
        return false;
      }
    }

    _pointsBalance += 10;
    _dollarBalance = _pointsBalance * 0.01;
    _lastDailyClaimDate = now;

    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_daily_${now.millisecondsSinceEpoch}',
        title: '🎁 Daily Check-in Bonus',
        description: 'Daily streak loyalty reward',
        points: 10,
        dollarAmount: 0.10,
        type: TransactionType.dailyReward,
        timestamp: now,
        status: 'Completed',
      ),
    );
    return true;
  }

  @override
  Future<bool> depositViaTopPay({
    required int points,
    required double inrAmount,
    required String paymentMethod,
    required String utrNumber,
  }) async {
    _pointsBalance += points;
    _dollarBalance = _pointsBalance * 0.01;

    final cleanMethod = paymentMethod
        .replaceAll('TopPay ', '')
        .replaceAll('Indian ', '')
        .replaceAll('TopPay', '')
        .trim();

    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_deposit_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Deposit',
        description: cleanMethod.isNotEmpty
            ? 'Credited $points Points via $cleanMethod'
            : 'Credited $points Points to wallet',
        points: points,
        dollarAmount: points * 0.01,
        type: TransactionType.deposit,
        timestamp: DateTime.now(),
        status: 'Completed',
        referenceId: utrNumber,
      ),
    );
    return true;
  }

  @override
  Future<bool> transferPoints({
    required String recipientName,
    required int points,
    String? note,
  }) async {
    if (points <= 0 || _pointsBalance < points) return false;

    _pointsBalance -= points;
    _dollarBalance = _pointsBalance * 0.01;

    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_transfer_${DateTime.now().millisecondsSinceEpoch}',
        title: '💸 Transferred to $recipientName',
        description: note?.isNotEmpty == true
            ? 'Note: $note'
            : 'Peer-to-peer points transfer',
        points: -points,
        dollarAmount: -(points * 0.01),
        type: TransactionType.transferSent,
        timestamp: DateTime.now(),
        status: 'Completed',
      ),
    );
    return true;
  }

  @override
  Future<bool> convertPointsToDollars({required int points}) async {
    if (points <= 0 || _pointsBalance < points) return false;

    // 100 points = $1.00 USD
    final usdConverted = points * 0.01;
    _pointsBalance -= points;
    _dollarBalance = _pointsBalance * 0.01;

    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_convert_${DateTime.now().millisecondsSinceEpoch}',
        title: '🔄 Converted to Dollar (\$USD)',
        description:
            'Exchanged $points Points for \$${usdConverted.toStringAsFixed(2)} USD cashout',
        points: -points,
        dollarAmount: usdConverted,
        type: TransactionType.convertedToUsd,
        timestamp: DateTime.now(),
        status: 'Processed',
      ),
    );
    return true;
  }

  @override
  Future<bool> withdrawViaTopPay({
    required int points,
    required double inrAmount,
    required String channel,
    required String orderNum,
  }) async {
    if (points <= 0 || _pointsBalance < points) return false;

    _pointsBalance -= points;
    _dollarBalance = _pointsBalance * 0.01;

    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_payout_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Withdraw via TopPay ($channel)',
        description:
            'Payout ₹${inrAmount.toStringAsFixed(inrAmount == inrAmount.roundToDouble() ? 0 : 2)} INR ($points Pts)',
        points: -points,
        dollarAmount: -(points * 0.01),
        type: TransactionType.topPayPayout,
        timestamp: DateTime.now(),
        status: 'Processing',
        referenceId: orderNum,
      ),
    );
    return true;
  }

  @override
  Future<bool> deductPointsForCall({
    required int points,
    required String callType,
    required String participantName,
    required int durationMinutes,
  }) async {
    if (_pointsBalance < points) return false;

    _pointsBalance -= points;
    _dollarBalance = _pointsBalance * 0.01;

    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_call_${DateTime.now().millisecondsSinceEpoch}',
        title: '📞 $callType with $participantName',
        description: '$durationMinutes min duration ($points points deducted)',
        points: -points,
        dollarAmount: -(points * 0.01),
        type: callType.toLowerCase().contains('video')
            ? TransactionType.videoCallDeduction
            : (callType.toLowerCase().contains('live')
                  ? TransactionType.liveStreamDeduction
                  : TransactionType.callDeduction),
        timestamp: DateTime.now(),
        status: 'Completed',
      ),
    );
    return true;
  }

  @override
  Future<void> resetForTesting() async {
    _pointsBalance = 500;
    _dollarBalance = 5.00;
    _lastDailyClaimDate = null;
    _initDefaults();
  }
}
