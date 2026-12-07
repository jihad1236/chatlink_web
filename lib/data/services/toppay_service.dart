import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../domain/models/user_profile.dart';

/// Order status codes from TopPay API:
/// 10 = Created, 20 = Processing, 30 = Success (terminal), 40 = Failure (terminal).
class TopPayStatus {
  static const int created = 10;
  static const int processing = 20;
  static const int success = 30;
  static const int failure = 40;

  static String label(int code) {
    switch (code) {
      case created:
        return 'Created';
      case processing:
        return 'Processing';
      case success:
        return 'Success';
      case failure:
        return 'Failure';
      default:
        return 'Unknown ($code)';
    }
  }

  static String slug(int code) {
    switch (code) {
      case created:
        return 'created';
      case processing:
        return 'processing';
      case success:
        return 'success';
      case failure:
        return 'failure';
      default:
        return 'unknown';
    }
  }

  static bool isTerminal(int code) => code == success || code == failure;
}

class TopPayHealthResult {
  final String status;
  final String service;
  final double uptime;
  final String timestamp;

  const TopPayHealthResult({
    required this.status,
    required this.service,
    required this.uptime,
    required this.timestamp,
  });

  factory TopPayHealthResult.fromJson(Map<String, dynamic> json) {
    return TopPayHealthResult(
      status: (json['status'] ?? 'unknown').toString(),
      service: (json['service'] ?? '').toString(),
      uptime: ((json['uptime'] as num?) ?? 0).toDouble(),
      timestamp: (json['timestamp'] ?? '').toString(),
    );
  }
}

class TopPayOrderResult {
  final bool ok;
  final String orderNum;
  final String platOrderNum;
  final String payUrl;
  final String? paytm;
  final String? upi;
  final String? gpay;
  final String? upiQrCode;
  final String? phonepe;
  final num orderAmount;
  final num realAmount;

  const TopPayOrderResult({
    required this.ok,
    required this.orderNum,
    required this.platOrderNum,
    required this.payUrl,
    this.paytm,
    this.upi,
    this.gpay,
    this.upiQrCode,
    this.phonepe,
    required this.orderAmount,
    required this.realAmount,
  });

  factory TopPayOrderResult.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? const {};
    return TopPayOrderResult(
      ok: json['ok'] == true,
      orderNum: (json['orderNum'] ?? '').toString(),
      platOrderNum: (data['platOrderNum'] ?? '').toString(),
      payUrl: (data['payUrl'] ?? '').toString(),
      paytm: data['paytm']?.toString(),
      upi: data['upi']?.toString(),
      gpay: data['gpay']?.toString(),
      upiQrCode: data['upiQrCode']?.toString(),
      phonepe: data['phonepe']?.toString(),
      orderAmount: (data['orderAmount'] as num?) ?? 0,
      realAmount: (data['realAmount'] as num?) ?? 0,
    );
  }
}

class TopPayQueryResult {
  final bool ok;
  final String platOrderNum;
  final String merchantCode;
  final String orderNum;
  final int status;
  final String orderAmount;
  final String realAmount;

  const TopPayQueryResult({
    required this.ok,
    required this.platOrderNum,
    required this.merchantCode,
    required this.orderNum,
    required this.status,
    required this.orderAmount,
    required this.realAmount,
  });

  String get statusLabel => TopPayStatus.label(status);
  String get statusSlug => TopPayStatus.slug(status);
  bool get isTerminal => TopPayStatus.isTerminal(status);
  bool get isSuccess => status == TopPayStatus.success;

  factory TopPayQueryResult.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? const {};
    final rawStatus = data['status'];
    final parsedStatus = rawStatus is int
        ? rawStatus
        : int.tryParse(rawStatus?.toString() ?? '') ?? 0;
    return TopPayQueryResult(
      ok: json['ok'] == true,
      platOrderNum: (data['platOrderNum'] ?? '').toString(),
      merchantCode: (data['merchantCode'] ?? '').toString(),
      orderNum: (data['orderNum'] ?? '').toString(),
      status: parsedStatus,
      orderAmount: (data['orderAmount'] ?? '').toString(),
      realAmount: (data['realAmount'] ?? '').toString(),
    );
  }
}

class TopPayPayoutResult {
  final bool ok;
  final String orderNum;
  final String platOrderNum;

  const TopPayPayoutResult({
    required this.ok,
    required this.orderNum,
    required this.platOrderNum,
  });

  factory TopPayPayoutResult.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? const {};
    return TopPayPayoutResult(
      ok: json['ok'] == true,
      orderNum: (json['orderNum'] ?? '').toString(),
      platOrderNum: (data['platOrderNum'] ?? '').toString(),
    );
  }
}

class TopPayMerchantBalance {
  final String merchantCode;
  final String totalAmount;
  final String balance;
  final String freeze;

  const TopPayMerchantBalance({
    required this.merchantCode,
    required this.totalAmount,
    required this.balance,
    required this.freeze,
  });

  factory TopPayMerchantBalance.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? const {};
    return TopPayMerchantBalance(
      merchantCode: (data['merchantCode'] ?? '').toString(),
      totalAmount: (data['totalAmount'] ?? '0.00').toString(),
      balance: (data['balance'] ?? '0.00').toString(),
      freeze: (data['freeze'] ?? '0.00').toString(),
    );
  }
}

class TopPayService {
  static const String baseUrl = 'https://heartlinkbackend.vercel.app';
  static const String _apiKey =
      'MIICeAIBADANBgkqhkiG9w0BAQEFAASCAmIwggJeAgEAAoGBAJU8gKFKD0luIYx7X8+JRdCIE0UDBctS6LjXxWLEv/EO7jDBTid6zYP1KmNgpd2DAWWtBFBSQ+gcNwVZZSBHJiSDqVvvJVs2FEbeBvfdv4X93+IYRAXksBasSW5Tpdshbo82pVL4V7wuKCuFLk9UxBHbpQjWAbfyF66RmwIbZD71AgMBAAECgYBjPe7UU2nDDSfmQg0++CyjNjqKRC5QPfxhH6w1uF1kMueXKJWOj42n2RutJpJmsj31nY8m0u4xpsG4HvCu/GGSFhhKZCHLvzp41oY2ubYj9nuFNU//81LycQjulWo2y0UUBY0k2piEt+SwPaiUNbT6nMxNMjlnjRe2okp/3rw+KQJBANG3YlZWoVbCEqzy64bJJLxiPsCA5ErGB0NzRGitq44xkhqGtR8ZZQyVz40pruNa58d73O2xyJSy5+fmZGn4E+sCQQC2LBnguj0CSCKub0mPDcunTTz9V79VXBBZdlB1/YGmRUx2s4sQrJNZS7rL4EqBQ3maIRnG+s+AXCSTfsYrV6CfAkEAxugnVfpelhoGepEAgNuggyivmgfl/2Gpm/jk5l/qOjib+ZrQiQmeBPzGWX4yiSM8eMDrP2sC8r5pJFMp5DRONwJBAJ4n4XuSFJ9jgwCPy3vvzSv9SYLk6E6yM9uHdUlKgoGYzk6Lh6M9QFuY/J49plFdBDiEnj16yCU3WeXXfTJpzB8CQQDMNMR/rIOTE9xGybS3mlQbt22AUnO6XhupWcckEKW4nPGxATwYBQzCY3i/9FTGN0vA+9ZPC2cwHtNxI2kXf3Vp';
  static const String _defaultRedirectUrl =
      'https://yourapp.com/payment-success';

  final http.Client _client;
  final FirebaseFirestore? _firestoreOverride;

  TopPayService({
    http.Client? client,
    FirebaseFirestore? firestore,
  })  : _client = client ?? http.Client(),
        _firestoreOverride = firestore;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  Map<String, String> get _headers => const {
        'Content-Type': 'application/json',
        'x-api-key': _apiKey,
      };

  Map<String, dynamic> _decodeResponse(http.Response response) {
    Map<String, dynamic> decoded;
    try {
      decoded = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw Exception(
        'Invalid response from payment server (HTTP ${response.statusCode})',
      );
    }

    if (response.statusCode == 401) {
      throw Exception('Unauthorized: Invalid API key');
    }
    if (response.statusCode == 429) {
      throw Exception('Rate limit exceeded. Please wait a moment and try again.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final toppayCode = decoded['toppayCode'];
      final msg =
          decoded['message'] ?? decoded['error'] ?? 'HTTP ${response.statusCode}';
      if (toppayCode != null) {
        throw Exception('$msg (Gateway code: $toppayCode)');
      }
      throw Exception('Payment request failed: $msg');
    }

    return decoded;
  }

  // ---------------------------------------------------------------------------
  // 1. Service & Health
  // ---------------------------------------------------------------------------

  Future<TopPayHealthResult> checkHealth() async {
    final response = await _client
        .get(Uri.parse('$baseUrl/health'), headers: _headers)
        .timeout(const Duration(seconds: 10));
    final decoded = _decodeResponse(response);
    return TopPayHealthResult.fromJson(decoded);
  }

  // ---------------------------------------------------------------------------
  // 2. Pay-In (Collect / Deposit)
  // ---------------------------------------------------------------------------

  /// POST /api/v1/pay/create
  Future<TopPayOrderResult> createPayOrder({
    required double orderAmount,
    String? orderNum,
    String? callback,
    String redirectUrl = _defaultRedirectUrl,
  }) async {
    final int normalizedAmount = orderAmount.round();
    if (normalizedAmount < 1) {
      throw Exception('Order amount must be at least ₹1');
    }

    final body = <String, dynamic>{
      'orderAmount': normalizedAmount,
      'redirectUrl': redirectUrl,
      if (orderNum != null && orderNum.isNotEmpty) 'orderNum': orderNum,
      if (callback != null && callback.isNotEmpty) 'callback': callback,
    };

    final response = await _client
        .post(
          Uri.parse('$baseUrl/api/v1/pay/create'),
          headers: _headers,
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 20));

    final decoded = _decodeResponse(response);
    final result = TopPayOrderResult.fromJson(decoded);
    if (!result.ok || result.payUrl.isEmpty) {
      final msg = decoded['message'] ??
          decoded['error'] ??
          'Failed to generate payment link';
      throw Exception(msg.toString());
    }
    return result;
  }

  /// POST /api/v1/pay/query
  Future<TopPayQueryResult> queryPayOrder({required String orderNum}) async {
    final response = await _client
        .post(
          Uri.parse('$baseUrl/api/v1/pay/query'),
          headers: _headers,
          body: jsonEncode({'orderNum': orderNum.trim()}),
        )
        .timeout(const Duration(seconds: 20));

    final decoded = _decodeResponse(response);
    final result = TopPayQueryResult.fromJson(decoded);
    if (!result.ok) {
      throw Exception(decoded['error']?.toString() ?? 'Failed to query order');
    }
    return result;
  }

  /// POST /api/v1/pay/supplement
  Future<String> supplementPayOrder({
    required String orderNum,
    required String utr,
  }) async {
    final trimmedOrder = orderNum.trim();
    final trimmedUtr = utr.trim();
    if (trimmedUtr.length < 6 || trimmedUtr.length > 64) {
      throw Exception('UTR must be between 6 and 64 characters');
    }

    final response = await _client
        .post(
          Uri.parse('$baseUrl/api/v1/pay/supplement'),
          headers: _headers,
          body: jsonEncode({
            'orderNum': trimmedOrder,
            'utr': trimmedUtr,
          }),
        )
        .timeout(const Duration(seconds: 20));

    final decoded = _decodeResponse(response);
    if (decoded['ok'] != true) {
      throw Exception(
        decoded['error']?.toString() ?? 'Supplement order failed',
      );
    }
    return (decoded['data'] ?? 'supplement order success').toString();
  }

  // ---------------------------------------------------------------------------
  // 3. Payout (Withdrawal)
  // ---------------------------------------------------------------------------

  /// POST /api/v1/payout/create
  /// payType: "1" = Bank account, "2" = UPI VPA.
  Future<TopPayPayoutResult> createPayoutOrder({
    required double orderAmount,
    required String payType,
    required String bankUsername,
    String? bankCode,
    String? bankAccount,
    String? upi,
    String? orderNum,
    String? callback,
  }) async {
    final amountStr = orderAmount == orderAmount.roundToDouble()
        ? orderAmount.toStringAsFixed(0)
        : orderAmount.toStringAsFixed(2);

    final body = <String, dynamic>{
      'orderAmount': amountStr,
      'payType': payType,
      'bankUsername': bankUsername.trim(),
      if (payType == '1' && bankCode != null) 'bankCode': bankCode.trim().toUpperCase(),
      if (payType == '1' && bankAccount != null) 'bankAccount': bankAccount.trim(),
      if (payType == '2' && upi != null) 'upi': upi.trim(),
      if (orderNum != null && orderNum.isNotEmpty) 'orderNum': orderNum.trim(),
      if (callback != null && callback.isNotEmpty) 'callback': callback.trim(),
    };

    final response = await _client
        .post(
          Uri.parse('$baseUrl/api/v1/payout/create'),
          headers: _headers,
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 20));

    final decoded = _decodeResponse(response);
    final result = TopPayPayoutResult.fromJson(decoded);
    if (!result.ok || result.orderNum.isEmpty) {
      throw Exception(
        decoded['message']?.toString() ??
            decoded['error']?.toString() ??
            'Failed to create payout order',
      );
    }
    return result;
  }

  /// POST /api/v1/payout/query
  Future<TopPayQueryResult> queryPayoutOrder({required String orderNum}) async {
    final response = await _client
        .post(
          Uri.parse('$baseUrl/api/v1/payout/query'),
          headers: _headers,
          body: jsonEncode({'orderNum': orderNum.trim()}),
        )
        .timeout(const Duration(seconds: 20));

    final decoded = _decodeResponse(response);
    final result = TopPayQueryResult.fromJson(decoded);
    if (!result.ok) {
      throw Exception(
        decoded['error']?.toString() ?? 'Failed to query payout order',
      );
    }
    return result;
  }

  // ---------------------------------------------------------------------------
  // 4. Merchant Balance
  // ---------------------------------------------------------------------------

  /// GET /api/v1/balance
  Future<TopPayMerchantBalance> getMerchantBalance() async {
    final response = await _client
        .get(Uri.parse('$baseUrl/api/v1/balance'), headers: _headers)
        .timeout(const Duration(seconds: 15));

    final decoded = _decodeResponse(response);
    if (decoded['ok'] != true) {
      throw Exception(
        decoded['error']?.toString() ?? 'Failed to fetch merchant balance',
      );
    }
    return TopPayMerchantBalance.fromJson(decoded);
  }

  // ---------------------------------------------------------------------------
  // 5. Firestore Persistence (User-linked payin & payout collections)
  // ---------------------------------------------------------------------------

  Map<String, dynamic> _buildUserMetadata(UserProfile? user) {
    User? firebaseUser;
    try {
      firebaseUser = FirebaseAuth.instance.currentUser;
    } catch (_) {}

    return {
      'userId': user?.id ?? firebaseUser?.uid ?? 'guest',
      'userName': user?.name ?? firebaseUser?.displayName ?? 'Guest',
      'userEmail': user?.email ?? firebaseUser?.email ?? '',
      'userPhone': firebaseUser?.phoneNumber ?? '',
      'userRole': user?.role.name ?? 'guest',
      'userAge': user?.age,
      'userGender': user?.gender,
      'userLocation': user?.location,
      'userTrustLevel': user?.trustLevel,
      'userVerificationStatus': user?.verificationStatus,
    };
  }

  /// Saves a pay-in order to `payin/{orderNum}` and `users/{uid}/wallet_transactions/{orderNum}`.
  Future<void> savePayinRecord({
    required TopPayOrderResult order,
    required double inrAmount,
    required int points,
    required int minutes,
    UserProfile? user,
    bool walletCredited = false,
  }) async {
    try {
      final userMeta = _buildUserMetadata(user);
      final userId = userMeta['userId'] as String;

      final payload = <String, dynamic>{
        ...userMeta,
        'type': 'payin',
        'orderNum': order.orderNum,
        'platOrderNum': order.platOrderNum,
        'payUrl': order.payUrl,
        'upi': order.upi,
        'upiQrCode': order.upiQrCode,
        'paytm': order.paytm,
        'phonepe': order.phonepe,
        'gpay': order.gpay,
        'orderAmount': order.orderAmount,
        'realAmount': order.realAmount,
        'inrAmount': inrAmount,
        'points': points,
        'minutes': minutes,
        'paymentMethod': 'TopPay',
        'statusCode': TopPayStatus.created,
        'status': TopPayStatus.slug(TopPayStatus.created),
        'walletCredited': walletCredited,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final payinCollection = _firestore.collection('payin');
      if (order.orderNum.isNotEmpty) {
        await payinCollection.doc(order.orderNum).set(payload);
        if (userId.isNotEmpty && userId != 'guest') {
          await _firestore
              .collection('users')
              .doc(userId)
              .collection('wallet_transactions')
              .doc(order.orderNum)
              .set(payload);
        }
      } else {
        await payinCollection.add(payload);
      }
    } catch (e) {
      debugPrint('Failed to save payin record to Firestore: $e');
    }
  }

  /// Updates `payin/{orderNum}` with live query status and optional `walletCredited` flag.
  Future<void> updatePayinStatus({
    required TopPayQueryResult query,
    String? userId,
    bool? walletCredited,
  }) async {
    try {
      final updates = <String, dynamic>{
        'platOrderNum': query.platOrderNum,
        'merchantCode': query.merchantCode,
        'orderAmount': num.tryParse(query.orderAmount) ?? query.orderAmount,
        'realAmount': num.tryParse(query.realAmount) ?? query.realAmount,
        'statusCode': query.status,
        'status': query.statusSlug,
        'walletCredited': ?walletCredited,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore
          .collection('payin')
          .doc(query.orderNum)
          .set(updates, SetOptions(merge: true));

      if (userId != null && userId.isNotEmpty && userId != 'guest') {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('wallet_transactions')
            .doc(query.orderNum)
            .set(updates, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('Failed to update payin status in Firestore: $e');
    }
  }

  /// Records a manual UTR supplement submission in `payin/{orderNum}`.
  Future<void> updatePayinSupplement({
    required String orderNum,
    required String utr,
    String? userId,
  }) async {
    try {
      final updates = <String, dynamic>{
        'utr': utr.trim(),
        'supplementSubmittedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore
          .collection('payin')
          .doc(orderNum)
          .set(updates, SetOptions(merge: true));

      if (userId != null && userId.isNotEmpty && userId != 'guest') {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('wallet_transactions')
            .doc(orderNum)
            .set(updates, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('Failed to update payin UTR in Firestore: $e');
    }
  }

  /// Saves a payout order to `payout/{orderNum}` and `users/{uid}/wallet_transactions/{orderNum}`.
  Future<void> savePayoutRecord({
    required TopPayPayoutResult payout,
    required double inrAmount,
    required int pointsDeducted,
    required String payType,
    required String bankUsername,
    String? bankCode,
    String? bankAccount,
    String? upi,
    UserProfile? user,
  }) async {
    try {
      final userMeta = _buildUserMetadata(user);
      final userId = userMeta['userId'] as String;

      final payload = <String, dynamic>{
        ...userMeta,
        'type': 'payout',
        'orderNum': payout.orderNum,
        'platOrderNum': payout.platOrderNum,
        'payType': payType,
        'payoutChannel': payType == '1' ? 'Bank Account' : 'UPI',
        'bankUsername': bankUsername.trim(),
        if (bankCode != null && bankCode.isNotEmpty)
          'bankCode': bankCode.trim().toUpperCase(),
        if (bankAccount != null && bankAccount.isNotEmpty)
          'bankAccount': bankAccount.trim(),
        if (upi != null && upi.isNotEmpty) 'upi': upi.trim(),
        'orderAmount': inrAmount,
        'inrAmount': inrAmount,
        'pointsDeducted': pointsDeducted,
        'paymentMethod': 'TopPay',
        'statusCode': TopPayStatus.created,
        'status': TopPayStatus.slug(TopPayStatus.created),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore.collection('payout').doc(payout.orderNum).set(payload);
      if (userId.isNotEmpty && userId != 'guest') {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('wallet_transactions')
            .doc(payout.orderNum)
            .set(payload);
      }
    } catch (e) {
      debugPrint('Failed to save payout record to Firestore: $e');
    }
  }

  /// Updates `payout/{orderNum}` with live query status.
  Future<void> updatePayoutStatus({
    required TopPayQueryResult query,
    String? userId,
  }) async {
    try {
      final updates = <String, dynamic>{
        'platOrderNum': query.platOrderNum,
        'merchantCode': query.merchantCode,
        'orderAmount': num.tryParse(query.orderAmount) ?? query.orderAmount,
        'realAmount': num.tryParse(query.realAmount) ?? query.realAmount,
        'statusCode': query.status,
        'status': query.statusSlug,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore
          .collection('payout')
          .doc(query.orderNum)
          .set(updates, SetOptions(merge: true));

      if (userId != null && userId.isNotEmpty && userId != 'guest') {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('wallet_transactions')
            .doc(query.orderNum)
            .set(updates, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('Failed to update payout status in Firestore: $e');
    }
  }

  /// Fetches recent pay-in orders from Firestore (optionally filtered by userId).
  Future<List<Map<String, dynamic>>> fetchPayinRecords({
    String? userId,
    int limit = 25,
  }) async {
    Query<Map<String, dynamic>> query = _firestore.collection('payin');
    if (userId != null && userId.isNotEmpty) {
      query = query.where('userId', isEqualTo: userId);
    } else {
      query = query.orderBy('createdAt', descending: true);
    }
    final snapshot = await query.limit(limit).get();
    return snapshot.docs.map((d) => {'id': d.id, ...d.data()}).toList();
  }

  /// Fetches recent payout orders from Firestore (optionally filtered by userId).
  Future<List<Map<String, dynamic>>> fetchPayoutRecords({
    String? userId,
    int limit = 25,
  }) async {
    Query<Map<String, dynamic>> query = _firestore.collection('payout');
    if (userId != null && userId.isNotEmpty) {
      query = query.where('userId', isEqualTo: userId);
    } else {
      query = query.orderBy('createdAt', descending: true);
    }
    final snapshot = await query.limit(limit).get();
    return snapshot.docs.map((d) => {'id': d.id, ...d.data()}).toList();
  }
}
