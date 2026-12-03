import 'dart:convert';

import 'package:chat_link/data/repositories/wallet_repository.dart';
import 'package:chat_link/data/services/toppay_service.dart';
import 'package:chat_link/presentation/providers/wallet_provider.dart';
import 'package:chat_link/presentation/screens/wallet/toppay_deposit_dialog.dart';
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
}
