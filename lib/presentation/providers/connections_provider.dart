import 'package:flutter/foundation.dart';
import '../../data/repositories/profile_repository.dart';
import '../../domain/models/match_item.dart';
import '../../domain/models/user_profile.dart';

enum ConnectionsTab { matches, activeUsers }

class ConnectionsProvider extends ChangeNotifier {
  final ProfileRepository _profileRepository;
  List<MatchItem> _matches = [];
  List<UserProfile> _activeUsers = [];
  ConnectionsTab _selectedTab = ConnectionsTab.matches;
  bool _isLoading = false;
  String _searchQuery = '';

  ConnectionsProvider(this._profileRepository) {
    loadData();
  }

  List<MatchItem> get matches {
    if (_searchQuery.isEmpty) return _matches;
    return _matches.where((m) =>
      m.user.name.toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();
  }

  List<UserProfile> get activeUsers {
    if (_searchQuery.isEmpty) return _activeUsers;
    return _activeUsers.where((u) =>
      u.name.toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();
  }

  ConnectionsTab get selectedTab => _selectedTab;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  int get matchesCount => _matches.length;
  int get activeUsersCount => _activeUsers.length;

  void setSelectedTab(ConnectionsTab tab) {
    if (_selectedTab == tab) return;
    _selectedTab = tab;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();
    _matches = await _profileRepository.getMatches();
    _activeUsers = await _profileRepository.getActiveUsers();
    _isLoading = false;
    notifyListeners();
  }
}
