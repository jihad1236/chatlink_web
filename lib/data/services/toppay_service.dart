import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../domain/models/user_profile.dart';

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

class TopPayService {
  static const String _createPayUrl =
      'https://heartlinkbackend.vercel.app/api/v1/pay/create';
  static const String _apiKey =
      'MIICeAIBADANBgkqhkiG9w0BAQEFAASCAmIwggJeAgEAAoGBAJU8gKFKD0luIYx7X8+JRdCIE0UDBctS6LjXxWLEv/EO7jDBTid6zYP1KmNgpd2DAWWtBFBSQ+gcNwVZZSBHJiSDqVvvJVs2FEbeBvfdv4X93+IYRAXksBasSW5Tpdshbo82pVL4V7wuKCuFLk9UxBHbpQjWAbfyF66RmwIbZD71AgMBAAECgYBjPe7UU2nDDSfmQg0++CyjNjqKRC5QPfxhH6w1uF1kMueXKJWOj42n2RutJpJmsj31nY8m0u4xpsG4HvCu/GGSFhhKZCHLvzp41oY2ubYj9nuFNU//81LycQjulWo2y0UUBY0k2piEt+SwPaiUNbT6nMxNMjlnjRe2okp/3rw+KQJBANG3YlZWoVbCEqzy64bJJLxiPsCA5ErGB0NzRGitq44xkhqGtR8ZZQyVz40pruNa58d73O2xyJSy5+fmZGn4E+sCQQC2LBnguj0CSCKub0mPDcunTTz9V79VXBBZdlB1/YGmRUx2s4sQrJNZS7rL4EqBQ3maIRnG+s+AXCSTfsYrV6CfAkEAxugnVfpelhoGepEAgNuggyivmgfl/2Gpm/jk5l/qOjib+ZrQiQmeBPzGWX4yiSM8eMDrP2sC8r5pJFMp5DRONwJBAJ4n4XuSFJ9jgwCPy3vvzSv9SYLk6E6yM9uHdUlKgoGYzk6Lh6M9QFuY/J49plFdBDiEnj16yCU3WeXXfTJpzB8CQQDMNMR/rIOTE9xGybS3mlQbt22AUnO6XhupWcckEKW4nPGxATwYBQzCY3i/9FTGN0vA+9ZPC2cwHtNxI2kXf3Vp';
  static const String _defaultRedirectUrl =
      'https://yourapp.com/payment-success';

  final http.Client _client;

  TopPayService({http.Client? client}) : _client = client ?? http.Client();

  /// Calls the TopPay create-order API with [orderAmount] and returns [TopPayOrderResult].
  Future<TopPayOrderResult> createPayOrder({
    required double orderAmount,
    String redirectUrl = _defaultRedirectUrl,
  }) async {
    final num normalizedAmount = orderAmount == orderAmount.roundToDouble()
        ? orderAmount.toInt()
        : orderAmount;

    final response = await _client
        .post(
          Uri.parse(_createPayUrl),
          headers: const {
            'Content-Type': 'application/json',
            'x-api-key': _apiKey,
          },
          body: jsonEncode({
            'orderAmount': normalizedAmount,
            'redirectUrl': redirectUrl,
          }),
        )
        .timeout(const Duration(seconds: 20));

    Map<String, dynamic> decoded;
    try {
      decoded = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw Exception(
        'Invalid response from payment server (HTTP ${response.statusCode})',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final msg = decoded['message'] ?? decoded['error'] ?? 'HTTP ${response.statusCode}';
      throw Exception('Payment request failed: $msg');
    }

    final result = TopPayOrderResult.fromJson(decoded);
    if (!result.ok || result.payUrl.isEmpty) {
      final msg = decoded['message'] ?? decoded['error'] ?? 'Failed to generate payment link';
      throw Exception(msg.toString());
    }

    return result;
  }

  /// Persists the user's payin transaction details to Firestore `payin` collection.
  Future<void> savePayinRecord({
    required TopPayOrderResult order,
    required double inrAmount,
    required int points,
    required int minutes,
    UserProfile? user,
  }) async {
    try {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      final payload = <String, dynamic>{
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
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final payinCollection = FirebaseFirestore.instance.collection('payin');
      if (order.orderNum.isNotEmpty) {
        await payinCollection.doc(order.orderNum).set(payload);
      } else {
        await payinCollection.add(payload);
      }
    } catch (e) {
      debugPrint('Failed to save payin record to Firestore: $e');
    }
  }
}
