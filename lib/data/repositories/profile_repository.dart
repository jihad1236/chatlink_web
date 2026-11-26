import '../../core/constants/app_constants.dart';
import '../../domain/models/match_item.dart';
import '../../domain/models/user_profile.dart';

abstract class ProfileRepository {
  Future<List<UserProfile>> getDiscoveryProfiles();
  Future<List<MatchItem>> getMatches();
  Future<List<UserProfile>> getActiveUsers();
  Future<void> likeProfile(UserProfile profile);
  Future<void> superLikeProfile(UserProfile profile);
  Future<void> passProfile(UserProfile profile);
}

class MockProfileRepository implements ProfileRepository {
  final List<UserProfile> _discoveryProfiles = List.of(AppConstants.mockDiscoveryProfiles);

  final List<MatchItem> _matches = [
    MatchItem(
      user: AppConstants.mockDiscoveryProfiles[1], // Swapnil
      matchedAt: DateTime.now().subtract(const Duration(hours: 3)),
      lastMessage: 'Swipe to meet your match!',
      lastMessageTime: DateTime.now().subtract(const Duration(minutes: 15)),
      unreadCount: 1,
      isActive: true,
    ),
    MatchItem(
      user: AppConstants.mockDiscoveryProfiles[2], // Yash
      matchedAt: DateTime.now().subtract(const Duration(days: 1)),
      lastMessage: 'Swipe to meet your match!',
      lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)),
      unreadCount: 0,
      isActive: false,
    ),
  ];

  @override
  Future<List<UserProfile>> getDiscoveryProfiles() async {
    return List.unmodifiable(_discoveryProfiles);
  }

  @override
  Future<List<MatchItem>> getMatches() async {
    return List.unmodifiable(_matches);
  }

  @override
  Future<List<UserProfile>> getActiveUsers() async {
    return _discoveryProfiles.where((p) => p.isOnline).toList();
  }

  @override
  Future<void> likeProfile(UserProfile profile) async {
    // If Priya or someone liked, add to matches!
    final match = MatchItem(
      user: profile,
      matchedAt: DateTime.now(),
      lastMessage: 'It\'s a Match! Say hello to ${profile.name} 👋',
      lastMessageTime: DateTime.now(),
      unreadCount: 1,
      isActive: profile.isOnline,
    );
    _matches.insert(0, match);
  }

  @override
  Future<void> superLikeProfile(UserProfile profile) async {
    await likeProfile(profile);
  }

  @override
  Future<void> passProfile(UserProfile profile) async {
    // profile passed
  }
}
