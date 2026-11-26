import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../data/repositories/chat_repository.dart';
import '../../domain/models/chat_message.dart';

class ChatProvider extends ChangeNotifier {
  final ChatRepository _chatRepository;
  String? _activeUserId;
  String _activeUserName = '';
  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _isTyping = false;
  bool _sosTriggered = false;

  ChatProvider(this._chatRepository);

  String? get activeUserId => _activeUserId;
  String get activeUserName => _activeUserName;
  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get isTyping => _isTyping;
  bool get sosTriggered => _sosTriggered;

  void clearSosTrigger() {
    _sosTriggered = false;
    notifyListeners();
  }

  Future<void> openChat(String userId, String userName) async {
    _activeUserId = userId;
    _activeUserName = userName;
    _isLoading = true;
    notifyListeners();

    _messages = await _chatRepository.getMessagesForUser(userId);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> sendMessage(String text, {String emergencySafeWord = 'heartlink sos'}) async {
    if (_activeUserId == null || text.trim().isEmpty) return;

    final trimmed = text.trim();

    // Check emergency safe word
    if (trimmed.toLowerCase() == emergencySafeWord.toLowerCase()) {
      _sosTriggered = true;
    }

    final newMsg = await _chatRepository.sendMessage(_activeUserId!, trimmed, isMe: true);
    _messages = List.of(_messages)..add(newMsg);
    notifyListeners();

    if (!_sosTriggered) {
      _simulatePartnerReply();
    }
  }

  void _simulatePartnerReply() {
    _isTyping = true;
    notifyListeners();

    Timer(const Duration(milliseconds: 1400), () async {
      _isTyping = false;
      if (_activeUserId == null) return;

      final sampleReplies = [
        'That sounds amazing! Tell me more ✨',
        'Haha totally agree! Love your positive energy 😊',
        'Same here! When are you free for a virtual coffee call?',
        'HeartLink feels so much safer than other apps honestly!',
      ];
      final replyText = sampleReplies[_messages.length % sampleReplies.length];

      final replyMsg = await _chatRepository.sendMessage(_activeUserId!, replyText, isMe: false);
      _messages = List.of(_messages)..add(replyMsg);
      notifyListeners();
    });
  }

  Future<void> triggerDemoScreenshotAlert() async {
    if (_activeUserId == null) return;
    final alert = await _chatRepository.triggerScreenshotAlert(_activeUserId!, _activeUserName);
    _messages = List.of(_messages)..add(alert);
    notifyListeners();
  }
}
