import 'package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';
import '../../data/repositories/auth_repository.dart';
import '../../domain/models/user_profile.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;
  UserProfile? _currentUser = AppConstants.guestUser;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider(this._authRepository) {
    _init();
  }

  UserProfile? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null && !_currentUser!.isGuest;
  bool get isGuest => _currentUser == null || _currentUser!.isGuest;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isRegularUser => _currentUser?.isRegularUser ?? false;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> _init() async {
    final user = await _authRepository.getCurrentUser();
    if (user != null) {
      _currentUser = user;
      notifyListeners();
    }
  }

  Future<bool> loginWithEmail(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _currentUser = await _authRepository.loginWithEmail(email, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginAsDemo() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    _currentUser = await _authRepository.loginAsDemo();
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> loginAsGuest() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    _currentUser = await _authRepository.loginAsGuest();
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> loginAsAdmin() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    _currentUser = await _authRepository.loginAsAdmin();
    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required int age,
    required String gender,
    String location = 'Delhi',
    String? bio,
    List<String>? tags,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _currentUser = await _authRepository.registerUser(
        name: name,
        email: email,
        password: password,
        age: age,
        gender: gender,
        location: location,
        bio: bio,
        tags: tags,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> updateProfile(UserProfile updated) async {
    _isLoading = true;
    notifyListeners();
    _currentUser = await _authRepository.updateProfile(updated);
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authRepository.sendPasswordResetEmail(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    _currentUser = await _authRepository.getCurrentUser();
    notifyListeners();
  }
}
