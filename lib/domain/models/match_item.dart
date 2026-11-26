import 'package:flutter/foundation.dart';
import 'user_profile.dart';

@immutable
class MatchItem {
  final UserProfile user;
  final DateTime matchedAt;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;
  final bool isActive;

  const MatchItem({
    required this.user,
    required this.matchedAt,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
    this.isActive = true,
  });

  MatchItem copyWith({
    UserProfile? user,
    DateTime? matchedAt,
    String? lastMessage,
    DateTime? lastMessageTime,
    int? unreadCount,
    bool? isActive,
  }) {
    return MatchItem(
      user: user ?? this.user,
      matchedAt: matchedAt ?? this.matchedAt,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      unreadCount: unreadCount ?? this.unreadCount,
      isActive: isActive ?? this.isActive,
    );
  }
}
