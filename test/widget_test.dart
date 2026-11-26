import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chat_link/core/widgets/download_app_dialog.dart';
import 'package:chat_link/main.dart';

void main() {
  setUp(() {
    DownloadAppDialog.resetForTesting();
  });

  testWidgets('HeartLinkApp website desktop smoke test (1280x800)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const HeartLinkApp());
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    expect(find.text('HeartLink'), findsWidgets);
    expect(find.text('More Than Dating'), findsWidgets);
    expect(find.text('Find Matches'), findsOneWidget);
    expect(find.text('Browse Singles'), findsWidgets);
    expect(find.text('Please Download Our App\n& Enjoy Everything Properly'), findsOneWidget);
    expect(find.text('Get It On Google Play'), findsWidgets);
  });

  testWidgets('HeartLinkApp tablet viewport smoke test (768x1024)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(768, 1024);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const HeartLinkApp());
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    expect(find.text('HeartLink'), findsWidgets);
    expect(find.text('More Than Dating'), findsWidgets);
    expect(find.text('Find Matches'), findsOneWidget);
  });

  testWidgets('HeartLinkApp mobile viewport smoke test (390x844)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const HeartLinkApp());
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    expect(find.text('HeartLink'), findsWidgets);
    expect(find.text('More Than Dating'), findsWidgets);
    expect(find.text('Find Matches'), findsOneWidget);
    expect(find.text('Browse Singles'), findsWidgets);
  });

  testWidgets('HeartLinkApp narrow mobile viewport smoke test (320x568)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const HeartLinkApp());
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    expect(find.text('HeartLink'), findsWidgets);
    expect(find.text('More Than Dating'), findsWidgets);
    expect(find.text('Find Matches'), findsOneWidget);
  });
}
