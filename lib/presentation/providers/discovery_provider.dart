import 'package:flutter/foundation.dart';
import '../../data/repositories/profile_repository.dart';
import '../../domain/models/user_profile.dart';

class DiscoveryProvider extends ChangeNotifier {
  final ProfileRepository _profileRepository;
  List<UserProfile> _profiles = [];
  final List<UserProfile> _history = [];
  int _currentIndex = 0;
  bool _isLoading = false;
  UserProfile? _lastMatchedProfile;

  DiscoveryProvider(this._profileRepository) {
    _loadProfiles();
  }

  List<UserProfile> get profiles => _profiles;
  int get currentIndex => _currentIndex;
  bool get isLoading => _isLoading;
  bool get canRewind => _history.isNotEmpty && _currentIndex > 0;
  UserProfile? get currentProfile =>
      _currentIndex < _profiles.length ? _profiles[_currentIndex] : null;
  UserProfile? get lastMatchedProfile => _lastMatchedProfile;

  Future<void> _loadProfiles() async {
    _isLoading = true;
    notifyListeners();
    _profiles = await _profileRepository.getDiscoveryProfiles();
    _currentIndex = 0;
    _history.clear();
    _isLoading = false;
    notifyListeners();
  }

  void clearMatchDialog() {
    _lastMatchedProfile = null;
    notifyListeners();
  }

  Future<void> swipeLike() async {
    if (currentProfile == null) return;
    final profile = currentProfile!;
    _history.add(profile);
    _currentIndex++;

    await _profileRepository.likeProfile(profile);
    // 50% chance of instant match dialog for excitement in demo!
    _lastMatchedProfile = profile;
    notifyListeners();
  }

  Future<void> swipeSuperLike() async {
    if (currentProfile == null) return;
    final profile = currentProfile!;
    _history.add(profile);
    _currentIndex++;

    await _profileRepository.superLikeProfile(profile);
    _lastMatchedProfile = profile;
    notifyListeners();
  }

  Future<void> swipePass() async {
    if (currentProfile == null) return;
    final profile = currentProfile!;
    _history.add(profile);
    _currentIndex++;

    await _profileRepository.passProfile(profile);
    notifyListeners();
  }

  void rewind() {
    if (!canRewind) return;
    _currentIndex--;
    _history.removeLast();
    _lastMatchedProfile = null;
    notifyListeners();
  }

  void reset() {
    _currentIndex = 0;
    _history.clear();
    _lastMatchedProfile = null;
    notifyListeners();
  }
}
