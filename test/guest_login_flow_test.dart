import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chat_link/core/widgets/download_app_dialog.dart';
import 'package:chat_link/core/widgets/login_required_dialog.dart';
import 'package:chat_link/data/repositories/auth_repository.dart';
import 'package:chat_link/data/repositories/chat_repository.dart';
import 'package:chat_link/data/repositories/profile_repository.dart';
import 'package:chat_link/data/repositories/wallet_repository.dart';
import 'package:chat_link/main.dart';
import 'package:chat_link/presentation/providers/auth_provider.dart';
import 'package:chat_link/presentation/providers/chat_provider.dart';
import 'package:chat_link/presentation/providers/connections_provider.dart';
import 'package:chat_link/presentation/providers/discovery_provider.dart';
import 'package:chat_link/presentation/providers/privacy_provider.dart';
import 'package:chat_link/presentation/providers/theme_provider.dart';
import 'package:chat_link/presentation/providers/wallet_provider.dart';
import 'package:chat_link/presentation/screens/admin/admin_dashboard_screen.dart';
import 'package:chat_link/presentation/screens/auth/login_screen.dart';
import 'package:chat_link/presentation/screens/auth/register_screen.dart';
import 'package:chat_link/presentation/screens/main_navigation_screen.dart';
import 'package:chat_link/presentation/screens/wallet/wallet_screen.dart';
import 'package:provider/provider.dart';

Widget createTestApp({
  MockAuthRepository? authRepo,
  MockProfileRepository? profileRepo,
  MockChatRepository? chatRepo,
  MockWalletRepository? walletRepo,
  Widget? home,
}) {
  final authRepository = authRepo ?? MockAuthRepository();
  final profileRepository = profileRepo ?? MockProfileRepository();
  final chatRepository = chatRepo ?? MockChatRepository();
  final walletRepository = walletRepo ?? MockWalletRepository();

  return MultiProvider(
    providers: [
      Provider<AuthRepository>.value(value: authRepository),
      Provider<ProfileRepository>.value(value: profileRepository),
      Provider<ChatRepository>.value(value: chatRepository),
      Provider<WalletRepository>.value(value: walletRepository),
      ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
      ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider(authRepository)),
      ChangeNotifierProvider<PrivacyProvider>(create: (_) => PrivacyProvider()),
      ChangeNotifierProvider<DiscoveryProvider>(create: (_) => DiscoveryProvider(profileRepository)),
      ChangeNotifierProvider<ConnectionsProvider>(create: (_) => ConnectionsProvider(profileRepository)),
      ChangeNotifierProvider<ChatProvider>(create: (_) => ChatProvider(chatRepository)),
      ChangeNotifierProvider<WalletProvider>(create: (_) => WalletProvider(walletRepository)),
    ],
    child: MaterialApp(
      home: home ?? const MainNavigationScreen(),
    ),
  );
}

void main() {
  setUp(() {
    DownloadAppDialog.resetForTesting();
  });

  testWidgets('Guest user visits website directly and sees Guest notice banner', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const HeartLinkApp());
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    // Close download app popup if visible
    if (find.byType(DownloadAppDialog).evaluate().isNotEmpty) {
      await tester.tap(find.text('Continue Exploring as Guest'));
      await tester.pumpAndSettle();
    }

    // Guest Mode notice banner should be displayed
    expect(find.textContaining('Browsing in Guest Mode'), findsWidgets);
    expect(find.text('Sign In'), findsWidgets);
    expect(find.text('Join Free'), findsWidgets);
  });

  testWidgets('Guest user attempting action triggers LoginRequiredDialog', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createTestApp());
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    // Close download app dialog if displayed
    if (find.byType(DownloadAppDialog).evaluate().isNotEmpty) {
      await tester.tap(find.text('Continue Exploring as Guest'));
      await tester.pumpAndSettle();
    }

    // Tap Wallet points badge in top nav as guest
    final walletBadge = find.textContaining('Pts');
    expect(walletBadge, findsOneWidget);
    await tester.tap(walletBadge);
    await tester.pumpAndSettle();

    // LoginRequiredDialog should open
    expect(find.byType(LoginRequiredDialog), findsOneWidget);
    expect(find.text('Sign In Required'), findsOneWidget);
    expect(find.textContaining('test123@gmail.com'), findsWidgets);
    expect(find.textContaining('admin@gmail.com'), findsWidgets);

    // Dismiss dialog
    await tester.tap(find.text('Continue Browsing as Guest'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginRequiredDialog), findsNothing);
  });

  testWidgets('LoginScreen fills User & Admin credentials and logs in as User (test123@gmail.com)', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final authRepo = MockAuthRepository();
    await tester.pumpWidget(createTestApp(
      authRepo: authRepo,
      home: const LoginScreen(),
    ));
    await tester.pumpAndSettle();

    // Check credentials selector cards are present
    expect(find.text('User Account'), findsOneWidget);
    expect(find.text('Admin Account'), findsOneWidget);
    expect(find.text('test123@gmail.com'), findsWidgets);
    expect(find.text('Password123@'), findsWidgets);

    // Tap Sign In button with user credentials
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    // User is logged in as Test User
    final currentUser = await authRepo.getCurrentUser();
    expect(currentUser?.email, 'test123@gmail.com');
    expect(currentUser?.isRegularUser, true);
  });

  testWidgets('LoginScreen logs in as Admin (admin@gmail.com / Admin123@) and opens AdminDashboardScreen', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final authRepo = MockAuthRepository();
    await tester.pumpWidget(createTestApp(
      authRepo: authRepo,
      home: const LoginScreen(),
    ));
    await tester.pumpAndSettle();

    // Tap Admin Account auto-fill card
    await tester.tap(find.text('Admin Account'));
    await tester.pumpAndSettle();

    // Tap Sign In
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    // Admin Dashboard should be open
    expect(find.byType(AdminDashboardScreen), findsOneWidget);
    expect(find.text('HeartLink Admin Console'), findsOneWidget);
  });

  testWidgets('LoginScreen shows error on invalid credentials', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(createTestApp(home: const LoginScreen()));
    await tester.pumpAndSettle();

    // Enter wrong credentials
    final emailField = find.widgetWithText(TextFormField, 'Email Address');
    final passField = find.widgetWithText(TextFormField, 'Password');

    await tester.enterText(emailField, 'wrong@gmail.com');
    await tester.enterText(passField, 'wrongpass123');
    await tester.pumpAndSettle();

    // Tap Sign In
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    // Error message should appear
    expect(find.textContaining('Invalid email or password'), findsOneWidget);
  });

  testWidgets('RegisterScreen registers new user and navigates to MainNavigationScreen', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final authRepo = MockAuthRepository();
    await tester.pumpWidget(createTestApp(
      authRepo: authRepo,
      home: const RegisterScreen(),
    ));
    await tester.pumpAndSettle();

    // Fill form
    await tester.enterText(find.widgetWithText(TextFormField, 'Full Name'), 'Alice Smith');
    await tester.enterText(find.widgetWithText(TextFormField, 'Email Address'), 'alice@example.com');
    await tester.enterText(find.widgetWithText(TextFormField, 'Create Password'), 'Alice123@');
    await tester.pumpAndSettle();

    // Submit
    await tester.tap(find.widgetWithText(ElevatedButton, 'Join HeartLink'));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    // Should navigate to MainNavigationScreen
    expect(find.byType(MainNavigationScreen), findsOneWidget);

    final currentUser = await authRepo.getCurrentUser();
    expect(currentUser?.name, 'Alice Smith');
    expect(currentUser?.email, 'alice@example.com');
  });

  testWidgets('Wallet screen shows Deposit in history without Indian TopPay', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final walletRepo = MockWalletRepository();
    await walletRepo.depositViaTopPay(
      points: 1000,
      inrAmount: 850.0,
      paymentMethod: 'UPI (GPay)',
      utrNumber: 'DEP_123456',
    );

    await tester.pumpWidget(createTestApp(
      walletRepo: walletRepo,
      home: const WalletScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Deposit'), findsWidgets);
    expect(find.textContaining('Indian TopPay'), findsNothing);
    expect(find.textContaining('TopPay Deposit'), findsNothing);
  });
}
