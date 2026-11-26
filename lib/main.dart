import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/chat_repository.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/wallet_repository.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/chat_provider.dart';
import 'presentation/providers/connections_provider.dart';
import 'presentation/providers/discovery_provider.dart';
import 'presentation/providers/privacy_provider.dart';
import 'presentation/providers/theme_provider.dart';
import 'presentation/providers/wallet_provider.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/main_navigation_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HeartLinkApp());
}

class HeartLinkApp extends StatelessWidget {
  const HeartLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authRepository = MockAuthRepository();
    final profileRepository = MockProfileRepository();
    final chatRepository = MockChatRepository();
    final walletRepository = MockWalletRepository();

    return MultiProvider(
      providers: [
        Provider<AuthRepository>.value(value: authRepository),
        Provider<ProfileRepository>.value(value: profileRepository),
        Provider<ChatRepository>.value(value: chatRepository),
        Provider<WalletRepository>.value(value: walletRepository),
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(authRepository),
        ),
        ChangeNotifierProvider<PrivacyProvider>(
          create: (_) => PrivacyProvider(),
        ),
        ChangeNotifierProvider<DiscoveryProvider>(
          create: (_) => DiscoveryProvider(profileRepository),
        ),
        ChangeNotifierProvider<ConnectionsProvider>(
          create: (_) => ConnectionsProvider(profileRepository),
        ),
        ChangeNotifierProvider<ChatProvider>(
          create: (_) => ChatProvider(chatRepository),
        ),
        ChangeNotifierProvider<WalletProvider>(
          create: (_) => WalletProvider(walletRepository),
        ),
      ],
      child: Consumer2<ThemeProvider, AuthProvider>(
        builder: (context, themeProv, authProv, _) {
          return MaterialApp(
            title: 'HeartLink - More Than Dating',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            themeMode: themeProv.themeMode,
            home: authProv.isAuthenticated
                ? const MainNavigationScreen()
                : const LoginScreen(),
          );
        },
      ),
    );
  }
}
