import 'package:flutter_test/flutter_test.dart';
import 'package:chat_link/data/repositories/auth_repository.dart';
import 'package:chat_link/data/repositories/chat_repository.dart';
import 'package:chat_link/data/repositories/profile_repository.dart';
import 'package:chat_link/data/repositories/wallet_repository.dart';
import 'package:chat_link/presentation/providers/auth_provider.dart';
import 'package:chat_link/presentation/providers/chat_provider.dart';
import 'package:chat_link/presentation/providers/connections_provider.dart';
import 'package:chat_link/presentation/providers/discovery_provider.dart';
import 'package:chat_link/presentation/providers/privacy_provider.dart';
import 'package:chat_link/presentation/providers/wallet_provider.dart';

void main() {
  group('PrivacyProvider Tests', () {
    test('Initial default privacy values are secure', () {
      final privacy = PrivacyProvider();
      expect(privacy.settings.showProfile, true);
      expect(privacy.settings.hidePhoneNumber, true);
      expect(privacy.settings.screenshotAlerts, true);
      expect(privacy.settings.nightSafetyMode, true);
      expect(privacy.settings.emergencySafeWord, 'heartlink sos');
    });

    test('Can toggle Incognito Mode and Screenshot Alerts', () {
      final privacy = PrivacyProvider();
      privacy.setIncognitoMode(true);
      expect(privacy.settings.incognitoMode, true);

      privacy.setScreenshotAlerts(false);
      expect(privacy.settings.screenshotAlerts, false);

      privacy.setEmergencySafeWord('protect me now');
      expect(privacy.settings.emergencySafeWord, 'protect me now');
    });
  });

  group('DiscoveryProvider Tests', () {
    test('Profiles can be liked, passed, and rewound', () async {
      final repo = MockProfileRepository();
      final discovery = DiscoveryProvider(repo);

      // wait for initial load
      await Future.delayed(const Duration(milliseconds: 50));

      expect(discovery.profiles.isNotEmpty, true);
      final firstProfile = discovery.currentProfile;
      expect(firstProfile?.name, 'Priya Sharma');

      // Swipe Like
      await discovery.swipeLike();
      expect(discovery.lastMatchedProfile?.name, 'Priya Sharma');
      expect(discovery.currentIndex, 1);

      // Rewind
      expect(discovery.canRewind, true);
      discovery.rewind();
      expect(discovery.currentIndex, 0);
      expect(discovery.currentProfile?.name, 'Priya Sharma');
    });
  });

  group('ChatProvider & Emergency SOS Tests', () {
    test('Emergency safe word triggers SOS lock', () async {
      final repo = MockChatRepository();
      final chat = ChatProvider(repo);

      await chat.openChat('p1', 'Priya Sharma');
      expect(chat.sosTriggered, false);

      // Send normal message
      await chat.sendMessage('Hello Priya');
      expect(chat.sosTriggered, false);
      expect(chat.messages.any((m) => m.text == 'Hello Priya'), true);

      // Send safe word
      await chat.sendMessage('heartlink sos', emergencySafeWord: 'heartlink sos');
      expect(chat.sosTriggered, true);
    });

    test('Screenshot alert simulation adds alert bubble', () async {
      final repo = MockChatRepository();
      final chat = ChatProvider(repo);

      await chat.openChat('p2', 'Swapnil');
      await chat.triggerDemoScreenshotAlert();

      expect(chat.messages.any((m) => m.text.contains('Screenshot Alert')), true);
    });
  });

  group('ConnectionsProvider Tests', () {
    test('Loads initial matches from Image 3 (Swapnil & Yash)', () async {
      final repo = MockProfileRepository();
      final connections = ConnectionsProvider(repo);

      await Future.delayed(const Duration(milliseconds: 50));
      expect(connections.matchesCount, 2);
      expect(connections.matches[0].user.name, 'Swapnil');
      expect(connections.matches[1].user.name, 'Yash');
    });
  });

  group('AuthProvider Tests', () {
    test('Guest, User, Admin, and Edit Profile roles', () async {
      final repo = MockAuthRepository();
      final auth = AuthProvider(repo);

      await Future.delayed(const Duration(milliseconds: 50));
      // Initially guest
      expect(auth.isGuest, true);
      expect(auth.isAdmin, false);

      // Login with Admin credentials
      await auth.loginWithEmail('admin@heartlink.app', 'admin123');
      expect(auth.isAdmin, true);
      expect(auth.isGuest, false);

      // Login with User credentials
      await auth.loginWithEmail('alex@heartlink.app', 'secret123');
      expect(auth.isRegularUser, true);
      expect(auth.isAdmin, false);
      expect(auth.currentUser?.name, 'alex');

      // Login as User Demo
      await auth.loginAsDemo();
      expect(auth.isRegularUser, true);
      expect(auth.currentUser?.name, 'Alex Johnson');

      // Edit Profile
      final updated = auth.currentUser!.copyWith(name: 'Alex The Great', bio: 'Updated bio');
      await auth.updateProfile(updated);
      expect(auth.currentUser?.name, 'Alex The Great');
      expect(auth.currentUser?.bio, 'Updated bio');

      // Logout reverts to Guest
      await auth.logout();
      expect(auth.isGuest, true);
    });
  });

  group('WalletProvider & Calling Points System Tests', () {
    test('Initial 500 Welcome Signup Bonus Points & \$5.00 USD value', () async {
      final repo = MockWalletRepository();
      final wallet = WalletProvider(repo);

      await Future.delayed(const Duration(milliseconds: 30));
      expect(wallet.pointsBalance, 500);
      expect(wallet.dollarBalance, 5.00);
      expect(wallet.availableCallMinutes, 5); // 500 / 100 = 5 minutes
      expect(wallet.canMakeCall, true);
    });

    test('Daily Check-in awards 10 Points with 20h cooldown', () async {
      final repo = MockWalletRepository();
      final wallet = WalletProvider(repo);
      await Future.delayed(const Duration(milliseconds: 30));

      // First claim should succeed (+10 points)
      final success = await wallet.claimDailyBonus();
      expect(success, true);
      expect(wallet.pointsBalance, 510);
      expect(wallet.canClaimDaily, false);

      // Immediate second claim should fail due to cooldown
      final secondClaim = await wallet.claimDailyBonus();
      expect(secondClaim, false);
      expect(wallet.pointsBalance, 510);
    });

    test('TopPay Indian payment gateway deposits INR and credits points', () async {
      final repo = MockWalletRepository();
      final wallet = WalletProvider(repo);
      await Future.delayed(const Duration(milliseconds: 30));

      final success = await wallet.depositTopPay(
        points: 1000,
        inrAmount: 850.0,
        paymentMethod: 'TopPay UPI (Google Pay)',
        utrNumber: 'TOPPAY_UTR_998877',
      );

      expect(success, true);
      expect(wallet.pointsBalance, 1500); // 500 + 1000
      expect(wallet.availableCallMinutes, 15);
    });

    test('Points Transfer to another user reduces sender balance', () async {
      final repo = MockWalletRepository();
      final wallet = WalletProvider(repo);
      await Future.delayed(const Duration(milliseconds: 30));

      final success = await wallet.transferPoints(
        recipientName: 'Priya Sharma',
        points: 150,
        note: 'Coffee treat',
      );

      expect(success, true);
      expect(wallet.pointsBalance, 350); // 500 - 150
    });

    test('Convert Points to USD Dollar cashout (100 Pts = \$1.00 USD)', () async {
      final repo = MockWalletRepository();
      final wallet = WalletProvider(repo);
      await Future.delayed(const Duration(milliseconds: 30));

      final success = await wallet.convertPointsToDollars(points: 200);
      expect(success, true);
      expect(wallet.pointsBalance, 300); // 500 - 200
      expect(wallet.dollarBalance, 3.00);
    });

    test('Calling System deducts 100 Points per 1 Minute of call and enforces balance', () async {
      final repo = MockWalletRepository();
      final wallet = WalletProvider(repo);
      await Future.delayed(const Duration(milliseconds: 30));

      expect(wallet.pointsBalance, 500);
      expect(wallet.canMakeCall, true);

      // 1 minute of Voice Call deduction
      final call1 = await wallet.deductCallMinute(
        callType: 'Voice Call',
        participantName: 'Priya Sharma',
        durationMinutes: 1,
      );
      expect(call1, true);
      expect(wallet.pointsBalance, 400); // 500 - 100

      // 1 minute of Video Call deduction
      final call2 = await wallet.deductCallMinute(
        callType: 'Video Call',
        participantName: 'Priya Sharma',
        durationMinutes: 2,
      );
      expect(call2, true);
      expect(wallet.pointsBalance, 300);

      // 3 more minutes to reach 0 points
      await wallet.deductCallMinute(callType: 'Video Call', participantName: 'Priya Sharma', durationMinutes: 3);
      await wallet.deductCallMinute(callType: 'Video Call', participantName: 'Priya Sharma', durationMinutes: 4);
      await wallet.deductCallMinute(callType: 'Video Call', participantName: 'Priya Sharma', durationMinutes: 5);

      expect(wallet.pointsBalance, 0);
      expect(wallet.availableCallMinutes, 0);
      expect(wallet.canMakeCall, false); // Less than 100 points, cannot call!

      // Attempting another call minute with 0 points fails
      final callOut = await wallet.deductCallMinute(
        callType: 'Video Call',
        participantName: 'Priya Sharma',
        durationMinutes: 6,
      );
      expect(callOut, false);
      expect(wallet.pointsBalance, 0);
    });
  });
}
