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
  });
  Future<UserProfile> updateProfile(UserProfile updatedProfile);
  Future<void> logout();
}

class MockAuthRepository implements AuthRepository {
  // 1st entry starts as Guest Explorer as requested!
  UserProfile? _currentUser = AppConstants.guestUser;

  @override
  Future<UserProfile?> getCurrentUser() async {
    return _currentUser;
  }

  @override
  Future<UserProfile> loginWithEmail(String email, String password) async {
    final lower = email.toLowerCase().trim();
    if (lower.contains('admin')) {
      _currentUser = AppConstants.adminUser;
      return _currentUser!;
    }

    _currentUser = AppConstants.currentUser.copyWith(
      name: email.split('@').first,
      email: email,
      role: UserRole.user,
    );
    return _currentUser!;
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
  }) async {
    _currentUser = UserProfile(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      age: age,
      bio: 'New HeartLink member looking for meaningful connections.',
      location: 'Delhi',
      imagePath: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=600&q=80',
      verificationStatus: 'Pending Verification',
      trustLevel: 'LOW TRUST',
      gender: gender,
      tags: ['Verified Seeker', 'Friendly'],
      isOnline: true,
      role: UserRole.user,
    );
    return _currentUser!;
  }

  @override
  Future<UserProfile> updateProfile(UserProfile updatedProfile) async {
    _currentUser = updatedProfile;
    return _currentUser!;
  }

  @override
  Future<void> logout() async {
    // Revert to Guest
    _currentUser = AppConstants.guestUser;
  }
}
