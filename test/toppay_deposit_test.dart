import 'dart:convert';

import 'package:chat_link/data/repositories/wallet_repository.dart';
import 'package:chat_link/data/services/toppay_service.dart';
import 'package:chat_link/presentation/providers/wallet_provider.dart';
import 'package:chat_link/presentation/screens/wallet/toppay_deposit_dialog.dart';
import 'package:chat_link/presentation/screens/wallet/toppay_withdraw_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

void main() {
  test('TopPayService.createPayOrder sends orderAmount and parses payUrl', () async {
    late Map<String, dynamic> capturedBody;
    late Map<String, String> capturedHeaders;

    final mockClient = MockClient((request) async {
      capturedHeaders = request.headers;
      capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(
        jsonEncode({
          'ok': true,
          'orderNum': 'PAY_1796290873703_b7e08b',
          'data': {
            'platOrderNum': 'PAY1578103838058364928',
            'payUrl':
                'https://cashier.yacla.vip/newcashier/#/v9?orderNum=test&mchId=123',
            'upi': '6205359710@nyes',
            'orderAmount': 500,
            'realAmount': 500,
          },
        }),
        200,
      );
    });

    final service = TopPayService(client: mockClient);
    final result = await service.createPayOrder(orderAmount: 500);

    expect(capturedHeaders['x-api-key'], isNotEmpty);
    expect(capturedBody['orderAmount'], 500);
    expect(result.ok, isTrue);
    expect(result.orderNum, 'PAY_1796290873703_b7e08b');
    expect(
      result.payUrl,
      'https://cashier.yacla.vip/newcashier/#/v9?orderNum=test&mchId=123',
    );
  });

  test('TopPayService handles health, pay/query, pay/supplement, payout/create, payout/query, balance',
      () async {
    final mockClient = MockClient((request) async {
      final path = request.url.path;
      if (path == '/health') {
        return http.Response(
          jsonEncode({
            'status': 'ok',
            'service': 'heartlink-backend',
            'uptime': 42.185,
            'timestamp': '2026-12-03T08:13:00.000Z',
          }),
          200,
        );
      }
      if (path == '/api/v1/pay/query') {
        return http.Response(
          jsonEncode({
            'ok': true,
            'data': {
              'platOrderNum': 'PAY1483771634191044608',
              'merchantCode': 'S820211021094748000001',
              'orderNum': 'PAY_1234',
              'status': 30,
              'orderAmount': '500',
              'realAmount': '500',
            },
          }),
          200,
        );
      }
      if (path == '/api/v1/pay/supplement') {
        return http.Response(
          jsonEncode({'ok': true, 'data': 'supplement order success'}),
          200,
        );
      }
      if (path == '/api/v1/payout/create') {
        return http.Response(
          jsonEncode({
            'ok': true,
            'orderNum': 'CASH_1796285450000_a1b2c3',
            'data': {'platOrderNum': 'PAY1483771634191044608'},
          }),
          200,
        );
      }
      if (path == '/api/v1/payout/query') {
        return http.Response(
          jsonEncode({
            'ok': true,
            'data': {
              'platOrderNum': 'PAY1483771634191044608',
              'merchantCode': 'S820211021094748000001',
              'orderNum': 'CASH_1796285450000_a1b2c3',
              'status': 30,
              'orderAmount': '100.00',
              'realAmount': '100.00',
            },
          }),
          200,
        );
      }
      if (path == '/api/v1/balance') {
        return http.Response(
          jsonEncode({
            'ok': true,
            'data': {
              'merchantCode': 'S820211021094748000001',
              'totalAmount': '10345.78',
              'balance': '9208.66',
              'freeze': '1137.12',
            },
          }),
          200,
        );
      }
      return http.Response('Not Found', 404);
    });

    final service = TopPayService(client: mockClient);

    final health = await service.checkHealth();
    expect(health.status, 'ok');

    final payQuery = await service.queryPayOrder(orderNum: 'PAY_1234');
    expect(payQuery.isSuccess, isTrue);
    expect(payQuery.statusLabel, 'Success');

    final supplementMsg = await service.supplementPayOrder(
      orderNum: 'PAY_1234',
      utr: '123456789012',
    );
    expect(supplementMsg, 'supplement order success');

    final payout = await service.createPayoutOrder(
      orderAmount: 100,
      payType: '2',
      bankUsername: 'Rahul Sharma',
      upi: 'rahul@ybl',
    );
    expect(payout.orderNum, 'CASH_1796285450000_a1b2c3');

    final payoutQuery = await service.queryPayoutOrder(
      orderNum: 'CASH_1796285450000_a1b2c3',
    );
    expect(payoutQuery.isSuccess, isTrue);

    final balance = await service.getMerchantBalance();
    expect(balance.balance, '9208.66');
    expect(balance.freeze, '1137.12');
  });

  testWidgets('TopPayDepositDialog shows fixed TopPay payment system without dropdown',
      (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => WalletProvider(MockWalletRepository()),
        child: const MaterialApp(
          home: Scaffold(
            body: TopPayDepositDialog(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('TopPay Payment System'), findsOneWidget);
    expect(find.text('FIXED'), findsOneWidget);
    expect(find.byType(DropdownButton<String>), findsNothing);
  });

  testWidgets('TopPayWithdrawDialog switches between UPI and Bank Account',
      (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => WalletProvider(MockWalletRepository()),
        child: const MaterialApp(
          home: Scaffold(
            body: TopPayWithdrawDialog(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Withdraw INR (TopPay)'), findsOneWidget);
    expect(find.text('UPI VPA Address'), findsOneWidget);

    await tester.tap(find.text('Bank Account'));
    await tester.pumpAndSettle();

    expect(find.text('IFSC Code (11 chars)'), findsOneWidget);
    expect(find.text('Bank Account Number'), findsOneWidget);
  });

  testWidgets(
      'TopPayDepositDialog displays upi, platOrderNum, copy icons, and payUrl button after order creation',
      (tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'ok': true,
          'orderNum': 'PAY_1796290873703_b7e08b',
          'data': {
            'platOrderNum': 'PAY1578103838058364928',
            'payUrl': 'https://cashier.yacla.vip/newcashier/#/v9?orderNum=test',
            'upi': '6205359710@nyes',
            'orderAmount': 850,
            'realAmount': 850,
          },
        }),
        200,
      );
    });

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => WalletProvider(MockWalletRepository()),
        child: MaterialApp(
          home: Scaffold(
            body: TopPayDepositDialog(
              topPayService: TopPayService(client: mockClient),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final payBtn = find.text('Pay ₹850 & Deposit 1000 Pts');
    await tester.ensureVisible(payBtn);
    await tester.tap(payBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Payment Initiated!'), findsOneWidget);
    expect(find.text('PAY1578103838058364928'), findsOneWidget);
    expect(find.text('6205359710@nyes'), findsOneWidget);
    expect(find.text('Open TopPay Payment Page'), findsOneWidget);
    expect(find.byIcon(Icons.copy_rounded), findsNWidgets(4));
  });
}
