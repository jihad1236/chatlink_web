import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_asset_icon.dart';
import '../../../core/widgets/optimized_image.dart';
import '../../../domain/models/chat_message.dart';
import '../../providers/chat_provider.dart';
import '../../providers/privacy_provider.dart';
import '../../providers/wallet_provider.dart';
import '../call/live_stream_screen.dart';
import '../call/video_call_screen.dart';
import '../call/voice_call_screen.dart';
import '../wallet/insufficient_points_dialog.dart';

class ChatDetailScreen extends StatefulWidget {
  final String userId;
  final String userName;
  final String userAvatar;
  final bool isOnline;
  final String verificationStatus;

  const ChatDetailScreen({
    super.key,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    this.isOnline = true,
    this.verificationStatus = 'Moderate • Verified',
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().openChat(widget.userId, widget.userName);
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    final privacy = context.read<PrivacyProvider>();
    final chat = context.read<ChatProvider>();

    chat.sendMessage(
      text,
      emergencySafeWord: privacy.settings.emergencySafeWord,
    );
    _textController.clear();

    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final privacy = context.watch<PrivacyProvider>();
    final settings = privacy.settings;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Stack(
              children: [
                ClipOval(
                  child: OptimizedImage(
                    imagePath: widget.userAvatar,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    cacheWidth: 100,
                  ),
                ),
                if (widget.isOnline && !settings.hideOnlineStatus)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 11,
                      height: 11,
                      decoration: const BoxDecoration(
                        color: AppConstants.onlineGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.userName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.isOnline ? 'Active now' : 'Offline',
                    style: TextStyle(
                      fontSize: 12,
                      color: widget.isOnline
                          ? AppConstants.onlineGreen
                          : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // Voice Call Button (100 Pts / min)
          IconButton(
            icon: const AppAssetIcon(AppIcons.telephoneCall, size: 22),
            tooltip: 'Voice Call (100 Pts/min)',
            onPressed: () {
              final wallet = context.read<WalletProvider>();
              if (!wallet.canMakeCall) {
                InsufficientPointsDialog.show(
                  context,
                  featureName: 'Voice Call',
                );
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VoiceCallScreen(
                    userId: widget.userId,
                    userName: widget.userName,
                    userAvatar: widget.userAvatar,
                  ),
                ),
              );
            },
          ),
          // Video Call Button (100 Pts / min)
          IconButton(
            icon: const AppAssetIcon(AppIcons.videoCalling, size: 22),
            tooltip: 'HD Video Call (100 Pts/min)',
            onPressed: () {
              final wallet = context.read<WalletProvider>();
              if (!wallet.canMakeCall) {
                InsufficientPointsDialog.show(
                  context,
                  featureName: 'HD Video Call',
                );
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VideoCallScreen(
                    userId: widget.userId,
                    userName: widget.userName,
                    userAvatar: widget.userAvatar,
                  ),
                ),
              );
            },
          ),
          // Live Session Stream
          IconButton(
            icon: const Icon(Icons.live_tv_rounded, color: Colors.amber),
            tooltip: 'Live Session Stream (100 Pts/min)',
            onPressed: () {
              final wallet = context.read<WalletProvider>();
              if (!wallet.canMakeCall) {
                InsufficientPointsDialog.show(
                  context,
                  featureName: 'Live Session Stream',
                );
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LiveStreamScreen(
                    hostName: widget.userName,
                    hostAvatar: widget.userAvatar,
                    streamTitle: 'Dating & Safety Talk',
                  ),
                ),
              );
            },
          ),
          // Simulate Screenshot Alert Button (as highlighted in prompt & screenshots)
          IconButton(
            icon: const Icon(Icons.screenshot_outlined),
            tooltip: 'Simulate Screenshot Alert',
            onPressed: () {
              context.read<ChatProvider>().triggerDemoScreenshotAlert();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('📸 Screenshot detected & reported to chat!'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
          // Safety Shield Info
          IconButton(
            icon: const AppAssetIcon(AppIcons.security, size: 22),
            tooltip: 'Safety & Protection Info',
            onPressed: () => _showSafetyInfo(context, settings),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Consumer<ChatProvider>(
        builder: (context, chat, _) {
          // If SOS was triggered
          if (chat.sosTriggered) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              chat.clearSosTrigger();
              _showEmergencySosDialog(context);
            });
          }

          final messages = chat.messages;

          return Column(
            children: [
              // Night Safety Mode banner if enabled
              if (settings.nightSafetyMode)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  color: const Color(0xFF673AB7).withValues(alpha: 0.15),
                  child: const Row(
                    children: [
                      AppAssetIcon(AppIcons.moon, size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Night Safety Mode is ON: Protects you from unwanted late-night pings.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF9C27B0),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Disappearing messages notice if enabled
              if (settings.disappearingMessages)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  color: Colors.amber.withValues(alpha: 0.1),
                  child: const Row(
                    children: [
                      Icon(Icons.timer_outlined, size: 16, color: Colors.amber),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Disappearing Messages Active: Chats vanish 24 hours after being read.',
                          style: TextStyle(fontSize: 11, color: Colors.amber),
                        ),
                      ),
                    ],
                  ),
                ),

              // Chat Messages List
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    return RepaintBoundary(
                      child: _buildMessageBubble(context, msg, isDark),
                    );
                  },
                ),
              ),

              // Typing indicator
              if (chat.isTyping && !settings.hideTypingIndicator)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Text(
                        '${widget.userName} is typing...',
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: isDark ? Colors.white54 : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

              // Input bar
              _buildInputBar(context, isDark),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMessageBubble(
    BuildContext context,
    ChatMessage msg,
    bool isDark,
  ) {
    if (msg.type == MessageType.screenshotAlert) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3CD),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFFB300), width: 1.2),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Color(0xFFE65100),
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                msg.text,
                style: const TextStyle(
                  color: Color(0xFFB78103),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final isMe = msg.isMe;
    final timeStr = DateFormat('hh:mm a').format(msg.timestamp);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.75,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isMe ? AppConstants.primaryGradient : null,
          color: isMe
              ? null
              : (isDark ? AppConstants.darkCard : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              msg.text,
              style: TextStyle(
                color: isMe
                    ? Colors.white
                    : (isDark ? Colors.white : Colors.black87),
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  timeStr,
                  style: TextStyle(
                    fontSize: 10,
                    color: isMe ? Colors.white70 : Colors.grey,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.done_all_rounded,
                    size: 14,
                    color: Colors.white70,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? AppConstants.darkSurface : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0x22FF2A85) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF221733)
                      : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _textController,
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: (_) => _sendMessage(),
                  decoration: const InputDecoration(
                    hintText:
                        'Type a message (or safe word "heartlink sos")...',
                    hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppConstants.primaryGradient,
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSafetyInfo(BuildContext context, dynamic settings) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  AppAssetIcon(AppIcons.security, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'HeartLink Smart Chat Safety',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text('• Phone numbers are masked by default.'),
              const SizedBox(height: 6),
              const Text(
                '• Screenshot Alerts immediately warn you if images or chats are captured.',
              ),
              const SizedBox(height: 6),
              const Text(
                '• Emergency Safe Word: Type "heartlink sos" at any time to block and trigger safe reporting.',
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryPink,
                  ),
                  child: const Text(
                    'Close',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEmergencySosDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF260D14),
          title: const Row(
            children: [
              Icon(Icons.warning_rounded, color: Colors.redAccent, size: 28),
              SizedBox(width: 8),
              Text(
                'Emergency SOS Triggered',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
          content: Text(
            'Emergency Safe Word was detected! \n\n'
            '${widget.userName} has been immediately blocked. Conversation transcripts have been archived securely for moderation review.',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context); // Exit chat
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              child: const Text(
                'Exit Chat & Block',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}
