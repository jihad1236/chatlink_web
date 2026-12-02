import 'package:flutter/material.dart';

import '../../domain/models/user_profile.dart';

class AppConstants {
  static const String appName = 'HeartLink';
  static const String appTagline = 'SAFE • VERIFIED • RESPECTFUL';
  static const String appHeadline = 'More Than Dating';
  static const String appSubheadline = 'A Safe & Private Space to Connect';

  // Primary Gradients (as in screenshots)
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFF2A85), Color(0xFFFF6543)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient purpleGradient = LinearGradient(
    colors: [Color(0xFF8A2BE2), Color(0xFFDA70D6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient blueGradient = LinearGradient(
    colors: [Color(0xFF1E88E5), Color(0xFF42A5F5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient orangeGradient = LinearGradient(
    colors: [Color(0xFFFF5722), Color(0xFFFF9800)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [Color(0xFF1C1329), Color(0xFF120A1C)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // App Colors
  static const Color primaryPink = Color(0xFFFF2A85);
  static const Color accentOrange = Color(0xFFFF6543);
  static const Color verifiedGold = Color(0xFFFFB300);
  static const Color onlineGreen = Color(0xFF00E676);
  static const Color darkBackground = Color(0xFF0D0614);
  static const Color darkSurface = Color(0xFF160E21);
  static const Color darkCard = Color(0xFF1F142D);
  static const Color lightBackground = Color(0xFFFFF9FA);
  static const Color lightSurface = Colors.white;
  static const Color textDarkPrimary = Color(0xFF1C1A24);
  static const Color textDarkSecondary = Color(0xFF6B7280);

  // Google Play Store Metadata
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.heartlink.app&pcampaignid=web_share';
  static const String appVersion = '3.4.6';
  static const String appUpdatedOn = 'Nov 20, 2026';
  static const String appRequiresAndroid = '7.0 and up';
  static const String appDownloads = '1,000+ downloads';
  static const String appContentRating = 'Mature 17+';
  static const String appOfferedBy = 'Shivam Innovations';
  static const String appInteractiveElements = 'Users Interact';

  // Initial Mock Discovery Profiles with Real Online Photos
  static const List<UserProfile> mockDiscoveryProfiles = [
    UserProfile(
      id: 'p1',
      name: 'Priya Sharma',
      age: 23,
      bio: 'Chai lover, book worm aur thodi si crazy. Life mein adventure chahiye!',
      location: 'Delhi',
      imagePath: 'https://images.pexels.com/photos/28943474/pexels-photo-28943474/free-photo-of-elegant-woman-in-orange-sari-with-traditional-attire.jpeg?auto=compress&cs=tinysrgb&w=600',
      verificationStatus: 'Moderate • Verified',
      trustLevel: 'VERIFIED',
      tags: ['Serious', 'Reading', 'Travel', 'Cooking'],
      isOnline: true,
      distance: '2 km away',
      gender: 'Female',
    ),
    UserProfile(
      id: 'p2',
      name: 'Swapnil',
      age: 25,
      bio: 'Tech enthusiast, photographer, and weekend trekker. Looking for genuine connection.',
      location: 'Mumbai',
      imagePath: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=600&q=80',
      verificationStatus: 'High • Verified',
      trustLevel: 'HIGH TRUST',
      tags: ['Photography', 'Trekking', 'Music', 'Coffee'],
      isOnline: true,
      distance: '5 km away',
      gender: 'Male',
    ),
    UserProfile(
      id: 'p3',
      name: 'Yash',
      age: 24,
      bio: 'Fitness freak and amateur chef. Always down for late night road trips & meaningful chats.',
      location: 'Bengaluru',
      imagePath: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=600&q=80',
      verificationStatus: 'Moderate • Verified',
      trustLevel: 'VERIFIED',
      tags: ['Fitness', 'Cooking', 'Road Trips', 'Podcasts'],
      isOnline: true,
      distance: '3 km away',
      gender: 'Male',
    ),
    UserProfile(
      id: 'p4',
      name: 'Ananya',
      age: 22,
      bio: 'Artist, cat mom, and classical dancer. Seeking someone who appreciates art and kindness.',
      location: 'Delhi',
      imagePath: 'https://images.pexels.com/photos/38520226/pexels-photo-38520226/free-photo-of-young-woman-in-traditional-red-sari-outdoors.jpeg?auto=compress&cs=tinysrgb&w=600',
      verificationStatus: 'High • Verified',
      trustLevel: 'HIGH TRUST',
      tags: ['Art', 'Cats', 'Dance', 'Design'],
      isOnline: true,
      distance: '4 km away',
      gender: 'Female',
    ),
    UserProfile(
      id: 'p5',
      name: 'Rohan',
      age: 26,
      bio: 'Startup founder by day, guitarist by night. Believer in deep conversations over coffee.',
      location: 'Pune',
      imagePath: 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?auto=format&fit=crop&w=600&q=80',
      verificationStatus: 'Moderate • Verified',
      trustLevel: 'VERIFIED',
      tags: ['Guitar', 'Startups', 'Coffee', 'Movies'],
      isOnline: true,
      distance: '6 km away',
      gender: 'Male',
    ),
    UserProfile(
      id: 'p6',
      name: 'Aisha',
      age: 23,
      bio: 'Foodie exploring street food around the world. Let’s talk philosophy, travel and memes.',
      location: 'Hyderabad',
      imagePath: 'https://images.pexels.com/photos/15675903/pexels-photo-15675903/free-photo-of-smiling-woman-in-traditional-clothing.jpeg?auto=compress&cs=tinysrgb&w=600',
      verificationStatus: 'Moderate • Verified',
      trustLevel: 'VERIFIED',
      tags: ['Foodie', 'Travel', 'Philosophy', 'Memes'],
      isOnline: false,
      distance: '7 km away',
      gender: 'Female',
    ),
    UserProfile(
      id: 'p7',
      name: 'Maya',
      age: 24,
      bio: 'Marine biologist & scuba enthusiast. Sunset walks on the beach and acoustic music.',
      location: 'Goa',
      imagePath: 'https://images.pexels.com/photos/27719401/pexels-photo-27719401/free-photo-of-a-woman-in-a-colorful-sari-holding-an-umbrella.jpeg?auto=compress&cs=tinysrgb&w=600',
      verificationStatus: 'High • Verified',
      trustLevel: 'HIGH TRUST',
      tags: ['Scuba', 'Beach', 'Biology', 'Sunsets'],
      isOnline: true,
      distance: '8 km away',
      gender: 'Female',
    ),
    UserProfile(
      id: 'p8',
      name: 'Kabir',
      age: 27,
      bio: 'Architect who loves indie cinema, sketching old monuments, and black coffee.',
      location: 'Kolkata',
      imagePath: 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=600&q=80',
      verificationStatus: 'Moderate • Verified',
      trustLevel: 'VERIFIED',
      tags: ['Architecture', 'Cinema', 'Sketching', 'Books'],
      isOnline: true,
      distance: '9 km away',
      gender: 'Male',
    ),
  ];

  // Default Accounts for Guest, User, and Admin
  static const UserProfile guestUser = UserProfile(
    id: 'guest_user',
    name: 'Guest Explorer',
    age: 22,
    bio: 'Browsing HeartLink as a guest. Sign up or download our app for unlimited matches and smart chats!',
    location: 'Delhi',
    imagePath: 'assets/images/logo.png',
    verificationStatus: 'Guest Mode',
    trustLevel: 'GUEST',
    tags: ['Guest', 'Explorer'],
    isOnline: true,
    distance: 'Nearby',
    gender: 'Other',
    email: 'guest@heartlink.app',
    role: UserRole.guest,
  );

  static const UserProfile currentUser = UserProfile(
    id: 'user_test',
    name: 'Test User',
    age: 24,
    bio: 'Explorer of life, software engineer, and foodie. Safety and mutual respect first!',
    location: 'Delhi',
    imagePath: 'assets/images/logo.png',
    verificationStatus: 'High • Verified',
    trustLevel: 'HIGH TRUST',
    tags: ['Tech', 'Music', 'Cooking', 'Travel'],
    isOnline: true,
    distance: '0 km',
    gender: 'Male',
    email: 'test123@gmail.com',
    role: UserRole.user,
  );

  static const UserProfile adminUser = UserProfile(
    id: 'admin_shivam',
    name: 'Shivam Administrator',
    age: 29,
    bio: 'HeartLink System Moderator & Safety Director at Shivam Innovations. Maintaining verified community standards.',
    location: 'Headquarters',
    imagePath: 'assets/images/logo.png',
    verificationStatus: 'System Admin • Superuser',
    trustLevel: 'ADMINISTRATOR',
    tags: ['Admin', 'Security', 'Moderation'],
    isOnline: true,
    distance: 'HQ',
    gender: 'Other',
    email: 'admin@gmail.com',
    role: UserRole.admin,
  );
}
