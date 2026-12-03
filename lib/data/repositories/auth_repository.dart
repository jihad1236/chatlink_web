import '../../core/constants/app_constants.dart';
import '../../domain/models/user_profile.dart';

abstract class AuthRepository {
  Future<UserProfile?> getCurrentUser();
  Future<UserProfile> loginWithEmail(String email, String password);
  Future<UserProfile> loginAsDemo();
  Future<UserProfile> loginAsGuest();
  Future<UserProfile> loginAsAdmin();
  Future<UserProfile> registerUser({
    required String name,
    required String email,
    required String password,
    required int age,
    required String gender,
    String location = 'Delhi',
    String? bio,
    List<String>? tags,
  });
  Future<UserProfile> updateProfile(UserProfile updatedProfile);
  Future<void> sendPasswordResetEmail(String email);
  Future<void> logout();
}

class MockAuthRepository implements AuthRepository {
  // 1st entry starts as Guest Explorer as requested!
  UserProfile? _currentUser = AppConstants.guestUser;

  // In-memory store for newly registered accounts: email -> (password, profile)
  final Map<String, ({String password, UserProfile profile})> _registeredAccounts = {};

  @override
  Future<UserProfile?> getCurrentUser() async {
    return _currentUser;
  }

  @override
  Future<UserProfile> loginWithEmail(String email, String password) async {
    final lower = email.toLowerCase().trim();
    final pwd = password.trim();

    // 1. Admin Credential: admin@gmail.com -> Admin123@ (or fallback admin@heartlink.app / admin123)
    if ((lower == 'admin@gmail.com' && pwd == 'Admin123@') ||
        (lower == 'admin@heartlink.app' && pwd == 'admin123')) {
      _currentUser = AppConstants.adminUser;
      return _currentUser!;
    }

    // 2. User Credential: test123@gmail.com -> Password123@ (or fallback alex@heartlink.app / secret123)
    if ((lower == 'test123@gmail.com' && pwd == 'Password123@') ||
        (lower == 'alex@heartlink.app' && pwd == 'secret123')) {
      _currentUser = AppConstants.currentUser;
      return _currentUser!;
    }

    // 3. Registered Accounts
    final reg = _registeredAccounts[lower];
    if (reg != null && reg.password == pwd) {
      _currentUser = reg.profile;
      return _currentUser!;
    }

    // Invalid credentials
    throw Exception('Invalid email or password. Please verify your credentials.');
  }

  @override
  Future<UserProfile> loginAsDemo() async {
    _currentUser = AppConstants.currentUser;
    return _currentUser!;
  }

  @override
  Future<UserProfile> loginAsGuest() async {
    _currentUser = AppConstants.guestUser;
    return _currentUser!;
  }

  @override
  Future<UserProfile> loginAsAdmin() async {
    _currentUser = AppConstants.adminUser;
    return _currentUser!;
  }

  @override
  Future<UserProfile> registerUser({
    required String name,
    required String email,
    required String password,
    required int age,
    required String gender,
    String location = 'Delhi',
    String? bio,
    List<String>? tags,
  }) async {
    final trimmedBio = bio?.trim();
    final newUser = UserProfile(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email.trim(),
      age: age,
      bio: (trimmedBio != null && trimmedBio.isNotEmpty)
          ? trimmedBio
          : 'New HeartLink member looking for meaningful connections.',
      location: location,
      imagePath: 'https://images.pexels.com/photos/28943474/pexels-photo-28943474/free-photo-of-elegant-woman-in-orange-sari-with-traditional-attire.jpeg?auto=compress&cs=tinysrgb&w=600',
      verificationStatus: 'Pending Verification',
      trustLevel: 'LOW TRUST',
      gender: gender,
      tags: (tags != null && tags.isNotEmpty)
          ? tags
          : ['Verified Seeker', 'Friendly'],
      isOnline: true,
      role: UserRole.user,
    );

    // Save so user can log in later with these credentials
    _registeredAccounts[email.toLowerCase().trim()] = (
      password: password.trim(),
      profile: newUser,
    );

    _currentUser = newUser;
    return _currentUser!;
  }

  @override
  Future<UserProfile> updateProfile(UserProfile updatedProfile) async {
    _currentUser = updatedProfile;
    return _currentUser!;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    if (!email.contains('@')) {
      throw Exception('Please enter a valid email address.');
    }
  }

  @override
  Future<void> logout() async {
    // Revert to Guest
    _currentUser = AppConstants.guestUser;
  }
}
