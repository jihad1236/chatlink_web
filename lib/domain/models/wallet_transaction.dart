enum TransactionType {
  signupBonus,
  dailyReward,
  deposit,
  topPayDeposit,
  callDeduction,
  videoCallDeduction,
  liveStreamDeduction,
  transferSent,
  transferReceived,
  convertedToUsd,
}

class WalletTransaction {
  final String id;
  final String title;
  final String description;
  final int points; // positive for credit, negative for debit
  final double? dollarAmount;
  final TransactionType type;
  final DateTime timestamp;
  final String status;
  final String? referenceId;

  const WalletTransaction({
    required this.id,
    required this.title,
    required this.description,
    required this.points,
    this.dollarAmount,
    required this.type,
    required this.timestamp,
    this.status = 'Completed',
    this.referenceId,
  });

  bool get isCredit => points > 0;
  bool get isDebit => points < 0;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'points': points,
    'dollarAmount': dollarAmount,
    'type': type.name,
    'timestamp': timestamp.toIso8601String(),
    'status': status,
    'referenceId': referenceId,
  };

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      points: json['points'] as int,
      dollarAmount: (json['dollarAmount'] as num?)?.toDouble(),
      type: TransactionType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => TransactionType.topPayDeposit,
      ),
      timestamp: DateTime.parse(json['timestamp'] as String),
      status: json['status'] as String? ?? 'Completed',
      referenceId: json['referenceId'] as String?,
    );
  }
}
