import 'package:flutter/foundation.dart';

enum UserRole { guest, user, admin }

@immutable
class UserProfile {
  final String id;
  final String name;
  final int age;
  final String bio;
  final String location;
  final String imagePath;
  final String verificationStatus; // e.g. "Moderate • Verified"
  final String trustLevel; // "HIGH TRUST", "VERIFIED", "LOW TRUST"
  final List<String> tags; // e.g. ["Serious", "Reading", "Travel", "Cooking"]
  final bool isOnline;
  final List<String> photos;
  final String distance;
  final String gender;
  final String email;
  final UserRole role;
  final bool isBanned;

  const UserProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.bio,
    required this.location,
    required this.imagePath,
    this.verificationStatus = 'Moderate • Verified',
    this.trustLevel = 'VERIFIED',
    this.tags = const [],
    this.isOnline = true,
    this.photos = const [],
    this.distance = '2 km away',
    this.gender = 'Female',
    this.email = 'user@heartlink.app',
    this.role = UserRole.user,
    this.isBanned = false,
  });

  bool get isGuest => role == UserRole.guest;
  bool get isAdmin => role == UserRole.admin;
  bool get isRegularUser => role == UserRole.user;

  UserProfile copyWith({
    String? id,
    String? name,
    int? age,
    String? bio,
    String? location,
    String? imagePath,
    String? verificationStatus,
    String? trustLevel,
    List<String>? tags,
    bool? isOnline,
    List<String>? photos,
    String? distance,
    String? gender,
    String? email,
    UserRole? role,
    bool? isBanned,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      imagePath: imagePath ?? this.imagePath,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      trustLevel: trustLevel ?? this.trustLevel,
      tags: tags ?? this.tags,
      isOnline: isOnline ?? this.isOnline,
      photos: photos ?? this.photos,
      distance: distance ?? this.distance,
      gender: gender ?? this.gender,
      email: email ?? this.email,
      role: role ?? this.role,
      isBanned: isBanned ?? this.isBanned,
    );
  }
}
