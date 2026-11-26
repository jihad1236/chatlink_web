import 'package:flutter/foundation.dart';

enum MessageType { text, screenshotAlert, systemAlert, image }

@immutable
class ChatMessage {
  final String id;
  final String senderId;
  final String text;
  final DateTime timestamp;
  final bool isMe;
  final MessageType type;
  final bool isDisappearing;
  final bool isRead;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.timestamp,
    required this.isMe,
    this.type = MessageType.text,
    this.isDisappearing = false,
    this.isRead = true,
  });

  ChatMessage copyWith({
    String? id,
    String? senderId,
    String? text,
    DateTime? timestamp,
    bool? isMe,
    MessageType? type,
    bool? isDisappearing,
    bool? isRead,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      isMe: isMe ?? this.isMe,
      type: type ?? this.type,
      isDisappearing: isDisappearing ?? this.isDisappearing,
      isRead: isRead ?? this.isRead,
    );
  }
}
