import 'package:flutter_test/flutter_test.dart';
import 'package:chat_link/data/repositories/auth_repository.dart';
import 'package:chat_link/data/repositories/chat_repository.dart';
import 'package:chat_link/data/repositories/profile_repository.dart';
import 'package:chat_link/presentation/providers/auth_provider.dart';
import 'package:chat_link/presentation/providers/chat_provider.dart';
import 'package:chat_link/presentation/providers/connections_provider.dart';
import 'package:chat_link/presentation/providers/discovery_provider.dart';
import 'package:chat_link/presentation/providers/privacy_provider.dart';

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
}
