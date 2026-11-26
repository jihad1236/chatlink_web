import '../../domain/models/chat_message.dart';

abstract class ChatRepository {
  Future<List<ChatMessage>> getMessagesForUser(String userId);
  Future<ChatMessage> sendMessage(String userId, String text, {bool isMe = true});
  Future<ChatMessage> triggerScreenshotAlert(String userId, String partnerName);
}

class MockChatRepository implements ChatRepository {
  final Map<String, List<ChatMessage>> _threads = {};

  MockChatRepository() {
    _initSampleThreads();
  }

  void _initSampleThreads() {
    // Thread with Swapnil (p2)
    _threads['p2'] = [
      ChatMessage(
        id: 'msg_1',
        senderId: 'p2',
        text: 'Hey! Nice to connect with you here on HeartLink 😊',
        timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
        isMe: false,
      ),
      ChatMessage(
        id: 'msg_2',
        senderId: 'user_me',
        text: 'Hey Swapnil! Saw you like photography and trekking. Where was your last trek?',
        timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        isMe: true,
      ),
      ChatMessage(
        id: 'msg_3',
        senderId: 'p2',
        text: 'I recently did the Triund trek in Himachal! The sunset above the clouds was magical 🏔️',
        timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
        isMe: false,
      ),
    ];

    // Thread with Yash (p3)
    _threads['p3'] = [
      ChatMessage(
        id: 'y_1',
        senderId: 'p3',
        text: 'Hello! Saw your profile, love your vibe!',
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
        isMe: false,
      ),
    ];

    // Thread with Priya (p1)
    _threads['p1'] = [
      ChatMessage(
        id: 'pr_1',
        senderId: 'p1',
        text: 'Hey there! Chai or coffee? Big debate before we talk book recommendations! ☕📖',
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        isMe: false,
      ),
    ];
  }

  @override
  Future<List<ChatMessage>> getMessagesForUser(String userId) async {
    return List.unmodifiable(_threads[userId] ?? []);
  }

  @override
  Future<ChatMessage> sendMessage(String userId, String text, {bool isMe = true}) async {
    final list = _threads.putIfAbsent(userId, () => []);
    final newMsg = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      senderId: isMe ? 'user_me' : userId,
      text: text,
      timestamp: DateTime.now(),
      isMe: isMe,
    );
    list.add(newMsg);
    return newMsg;
  }

  @override
  Future<ChatMessage> triggerScreenshotAlert(String userId, String partnerName) async {
    final list = _threads.putIfAbsent(userId, () => []);
    final alertMsg = ChatMessage(
      id: 'alert_${DateTime.now().millisecondsSinceEpoch}',
      senderId: 'system',
      text: '📸 Screenshot Alert: $partnerName took a screenshot of this conversation.',
      timestamp: DateTime.now(),
      isMe: false,
      type: MessageType.screenshotAlert,
    );
    list.add(alertMsg);
    return alertMsg;
  }
}
