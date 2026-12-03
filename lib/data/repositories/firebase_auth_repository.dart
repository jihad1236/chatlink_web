import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/models/user_profile.dart';
import 'auth_repository.dart';

/// Cost-optimized [AuthRepository] backed by Firebase Auth & Cloud Firestore.
///
/// Minimizes Firestore reads/writes using:
/// - In-memory caching for the current user and admin user list
/// - One-time paginated `.get(limit: 50)` instead of continuous `.snapshots()`
/// - Single-write registration & on-demand updates (no redundant login writes)
class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  UserProfile? _cachedCurrentUser;
  List<UserProfile>? _cachedUsers;

  FirebaseAuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  static bool _isAdminEmail(String email) {
    final normalized = email.trim().toLowerCase();
    return normalized == 'admin123@gmail.com' || normalized == 'admin@gmail.com';
  }

  static const String _defaultAvatarUrl =
      'https://images.pexels.com/photos/28943474/pexels-photo-28943474/free-photo-of-elegant-woman-in-orange-sari-with-traditional-attire.jpeg?auto=compress&cs=tinysrgb&w=600';

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  /// Fetches registered users from Firestore `users` collection with caching
  /// and a hard limit of 50 documents to stay well within the free Spark tier.
  Future<List<UserProfile>> fetchUsers({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedUsers != null) {
      return _cachedUsers!;
    }
    final snapshot = await _usersCollection
        .limit(50)
        .get()
        .timeout(const Duration(seconds: 5));
    final users = snapshot.docs
        .map((doc) => _profileFromMap(doc.id, doc.data()))
        .toList();
    _cachedUsers = users;
    return users;
  }

  /// Updates a user's trust level in Firestore `users/{uid}` and local cache.
  Future<void> updateUserTrustLevel(String uid, String trustLevel) async {
    final verificationStatus = trustLevel == 'HIGH TRUST'
        ? 'High • Verified'
        : (trustLevel == 'VERIFIED'
            ? 'Moderate • Verified'
            : 'Pending Verification');

    await _usersCollection.doc(uid).set({
      'trustLevel': trustLevel,
      'verificationStatus': verificationStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (_cachedUsers != null) {
      _cachedUsers = _cachedUsers!
          .map((u) => u.id == uid
              ? u.copyWith(
                  trustLevel: trustLevel,
                  verificationStatus: verificationStatus,
                )
              : u)
          .toList();
    }
  }

  /// Deletes a user's document from Firestore `users/{uid}` and local cache.
  Future<void> deleteUser(String uid) async {
    await _usersCollection.doc(uid).delete();
    if (_cachedUsers != null) {
      _cachedUsers = _cachedUsers!.where((u) => u.id != uid).toList();
    }
  }

  @override
  Future<UserProfile?> getCurrentUser() async {
    User? firebaseUser = _auth.currentUser;
    if (firebaseUser == null) {
      try {
        firebaseUser = await _auth
            .authStateChanges()
            .first
            .timeout(const Duration(seconds: 2));
      } catch (_) {
        firebaseUser = _auth.currentUser;
      }
    }

    if (firebaseUser == null) {
      _cachedCurrentUser = null;
      return AppConstants.guestUser;
    }

    if (_cachedCurrentUser != null &&
        _cachedCurrentUser!.id == firebaseUser.uid) {
      return _cachedCurrentUser!;
    }

    final profile = await _buildProfileFromFirebaseUser(firebaseUser);
    _cachedCurrentUser = profile;
    return profile;
  }

  @override
  Future<UserProfile> loginWithEmail(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw Exception('Sign in failed. Please try again.');
      }
      final profile = await _buildProfileFromFirebaseUser(user);
      _cachedCurrentUser = profile;
      return profile;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e));
    }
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
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw Exception('Registration failed. Please try again.');
      }

      final trimmedName = name.trim();
      final trimmedBio = bio?.trim();
      await user.updateDisplayName(trimmedName);
      await user.updatePhotoURL(_defaultAvatarUrl);

      final isAdminEmail = _isAdminEmail(email);
      final profile = UserProfile(
        id: user.uid,
        name: trimmedName,
        email: email.trim(),
        age: age,
        bio: (trimmedBio != null && trimmedBio.isNotEmpty)
            ? trimmedBio
            : 'HeartLink member from $location.',
        location: location,
        imagePath: _defaultAvatarUrl,
        verificationStatus:
            isAdminEmail ? 'System Admin • Superuser' : 'Verified Member',
        trustLevel: isAdminEmail ? 'ADMINISTRATOR' : 'VERIFIED',
        gender: gender,
        tags: (tags != null && tags.isNotEmpty)
            ? tags
            : const ['Travel', 'Music'],
        isOnline: true,
        role: isAdminEmail ? UserRole.admin : UserRole.user,
      );

      // Single Firestore write on registration + update local caches.
      await _saveProfileToFirestore(
        user.uid,
        profile,
        isNewUser: true,
        rethrowOnError: true,
      );
      _cachedCurrentUser = profile;
      _cachedUsers = null;
      return profile;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e));
    }
  }

  @override
  Future<UserProfile> updateProfile(UserProfile updatedProfile) async {
    final user = _auth.currentUser;
    if (user != null) {
      try {
        if (user.displayName != updatedProfile.name) {
          await user.updateDisplayName(updatedProfile.name);
        }
        if (updatedProfile.imagePath.startsWith('http') &&
            user.photoURL != updatedProfile.imagePath) {
          await user.updatePhotoURL(updatedProfile.imagePath);
        }
      } catch (_) {
        // Ignore Auth metadata sync errors and persist to Firestore.
      }
      await _saveProfileToFirestore(user.uid, updatedProfile);
      _cachedCurrentUser = updatedProfile;
      if (_cachedUsers != null) {
        _cachedUsers = _cachedUsers!
            .map((u) => u.id == user.uid ? updatedProfile : u)
            .toList();
      }
    }
    return updatedProfile;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapAuthError(e));
    }
  }

  @override
  Future<void> logout() async {
    _cachedCurrentUser = null;
    _cachedUsers = null;
    await _auth.signOut();
  }

  @override
  Future<UserProfile> loginAsDemo() async {
    return AppConstants.currentUser;
  }

  @override
  Future<UserProfile> loginAsGuest() async {
    _cachedCurrentUser = null;
    await _auth.signOut();
    return AppConstants.guestUser;
  }

  @override
  Future<UserProfile> loginAsAdmin() async {
    return AppConstants.adminUser;
  }

  Future<UserProfile> _buildProfileFromFirebaseUser(User user) async {
    final email = user.email ?? '';
    final isAdminEmail = _isAdminEmail(email);

    try {
      final doc = await _usersCollection
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 4));
      if (doc.exists && doc.data() != null) {
        return _profileFromMap(user.uid, doc.data()!, fallbackUser: user);
      }
    } catch (_) {
      // Fall back below if Firestore read fails or isn't initialized yet.
    }

    final fallbackProfile = UserProfile(
      id: user.uid,
      name: (user.displayName != null && user.displayName!.trim().isNotEmpty)
          ? user.displayName!
          : (email.isNotEmpty ? email.split('@').first : 'HeartLink User'),
      email: email,
      age: 24,
      bio: 'HeartLink verified member.',
      location: 'Delhi',
      imagePath: user.photoURL ?? _defaultAvatarUrl,
      verificationStatus:
          isAdminEmail ? 'System Admin • Superuser' : 'Verified Member',
      trustLevel: isAdminEmail ? 'ADMINISTRATOR' : 'VERIFIED',
      gender: 'Prefer not to say',
      tags: const ['Verified', 'Friendly'],
      isOnline: true,
      role: isAdminEmail ? UserRole.admin : UserRole.user,
    );

    // Backfill once only when the document does not exist yet.
    await _saveProfileToFirestore(user.uid, fallbackProfile, isNewUser: true);
    return fallbackProfile;
  }

  UserProfile _profileFromMap(
    String uid,
    Map<String, dynamic> data, {
    User? fallbackUser,
  }) {
    final email = (data['email'] as String?) ?? fallbackUser?.email ?? '';
    final isAdminEmail = _isAdminEmail(email);
    final roleStr =
        isAdminEmail ? 'admin' : ((data['role'] as String?) ?? 'user');
    final displayName = (data['name'] as String?) ??
        fallbackUser?.displayName ??
        (email.isNotEmpty ? email.split('@').first : 'HeartLink User');

    return UserProfile(
      id: uid,
      name: displayName,
      email: email,
      age: (data['age'] as num?)?.toInt() ?? 24,
      bio: (data['bio'] as String?) ?? 'HeartLink verified member.',
      location: (data['location'] as String?) ?? 'Delhi',
      imagePath: (data['imagePath'] as String?) ??
          fallbackUser?.photoURL ??
          _defaultAvatarUrl,
      verificationStatus: (data['verificationStatus'] as String?) ??
          (roleStr == 'admin'
              ? 'System Admin • Superuser'
              : 'Verified Member'),
      trustLevel: (data['trustLevel'] as String?) ??
          (roleStr == 'admin' ? 'ADMINISTRATOR' : 'VERIFIED'),
      gender: (data['gender'] as String?) ?? 'Prefer not to say',
      tags: (data['tags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList(growable: false) ??
          const ['Verified', 'Friendly'],
      isOnline: (data['isOnline'] as bool?) ?? true,
      role: roleStr == 'admin' ? UserRole.admin : UserRole.user,
    );
  }

  Future<void> _saveProfileToFirestore(
    String uid,
    UserProfile profile, {
    bool isNewUser = false,
    bool rethrowOnError = false,
  }) async {
    try {
      final payload = <String, dynamic>{
        'uid': uid,
        'name': profile.name,
        'email': profile.email,
        'age': profile.age,
        'bio': profile.bio,
        'location': profile.location,
        'imagePath': profile.imagePath,
        'verificationStatus': profile.verificationStatus,
        'trustLevel': profile.trustLevel,
        'gender': profile.gender,
        'tags': profile.tags,
        'isOnline': profile.isOnline,
        'role': profile.isAdmin ? 'admin' : 'user',
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (isNewUser) {
        payload['createdAt'] = FieldValue.serverTimestamp();
      }
      await _usersCollection
          .doc(uid)
          .set(payload, SetOptions(merge: true))
          .timeout(const Duration(seconds: 4));
    } catch (e) {
      if (rethrowOnError) {
        throw Exception(
          'Account created, but failed to save profile to Firestore: $e',
        );
      }
    }
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password. Please check your credentials.';
      case 'email-already-in-use':
        return 'An account already exists with this email. Please sign in.';
      case 'weak-password':
        return 'Password is too weak. Please use at least 6 characters.';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not enabled in Firebase Console yet.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
