import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/widgets/accessible_button.dart';
import '../../../../core/widgets/listen_button.dart';
import '../../domain/chat_models.dart';

class ChatDetailScreen extends ConsumerStatefulWidget {
  final String threadId;
  final ChatThread? initialThread;

  const ChatDetailScreen({
    super.key,
    required this.threadId,
    this.initialThread,
  });

  @override
  ConsumerState<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends ConsumerState<ChatDetailScreen> {
  final _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _isRecordingVoice = false;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadMessages() async {
    setState(() => _isLoading = true);
    final chatRepo = ref.read(chatRepositoryProvider);
    final msgs = await chatRepo.getMessages(widget.threadId);
    if (!mounted) return;
    setState(() {
      _messages = List.from(msgs);
      _isLoading = false;
    });
  }

  void _sendMessage({String? customContent, ChatMessageType type = ChatMessageType.text}) async {
    final text = customContent ?? _messageController.text.trim();
    if (text.isEmpty) return;

    final user = ref.read(currentUserProvider);
    final chatRepo = ref.read(chatRepositoryProvider);

    final newMsg = ChatMessage(
      id: 'msg-${DateTime.now().millisecondsSinceEpoch}',
      threadId: widget.threadId,
      senderId: user?.id ?? 'demo-user',
      senderName: user?.name ?? 'You',
      type: type,
      content: text,
      translatedContent: type == ChatMessageType.text ? 'अनुवाद: $text' : null,
      status: MessageStatus.delivered,
      timestamp: DateTime.now(),
    );

    _messageController.clear();
    setState(() {
      _messages.add(newMsg);
    });

    await chatRepo.sendMessage(newMsg);

    // Auto scroll to bottom
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _simulateVoiceNote() {
    setState(() => _isRecordingVoice = true);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.mic, color: AppColors.errorRed),
            SizedBox(width: 8),
            Text('Recording Voice Note'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Notice: Audio is recorded only with your explicit tap.'),
            SizedBox(height: 12),
            LinearProgressIndicator(color: AppColors.errorRed),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _isRecordingVoice = false);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.send, size: 18),
            label: const Text('Send Audio Note'),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _isRecordingVoice = false);
              _sendMessage(
                customContent: 'Voice note (0:14) • "Crop moisture is under 11%"',
                type: ChatMessageType.voiceNote,
              );
            },
          ),
        ],
      ),
    );
  }

  void _toggleTranslation(String messageId) {
    setState(() {
      final idx = _messages.indexWhere((m) => m.id == messageId);
      if (idx != -1) {
        _messages[idx] = _messages[idx].copyWith(
          isTranslationActive: !_messages[idx].isTranslationActive,
        );
      }
    });
  }

  void _showReportDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report Conversation'),
        content: const Text(
          'Flag this conversation to agricultural marketplace moderators for offensive language, fraudulent biddings, or breach of terms.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Report submitted to moderation review team.'),
                  backgroundColor: AppColors.errorRed,
                ),
              );
            },
            child: const Text('Submit Report'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    final participantName = widget.initialThread?.participantName ?? 'Kisan Agro Traders';
    final cropContext = widget.initialThread?.cropContext ?? 'Sharbati Wheat (150 qtl)';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(participantName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            Text('Lot: $cropContext', style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        actions: [
          // Encrypted Call Button
          IconButton(
            icon: const Icon(Icons.call),
            tooltip: 'Audio Call (Encrypted)',
            onPressed: () {
              context.push('/call/${widget.threadId}');
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (val) {
              if (val == 'report') _showReportDialog();
              if (val == 'block') {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Participant blocked.')),
                );
              }
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(value: 'report', child: Text('Report User')),
              const PopupMenuItem(value: 'block', child: Text('Block User')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Safe Notice Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              color: AppColors.surfaceCardLight,
              child: const Row(
                children: [
                  Icon(Icons.lock, size: 16, color: AppColors.primaryGreen),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Phone numbers masked. No recording without notice & consent.',
                      style: TextStyle(fontSize: 11, color: AppColors.textMutedLight),
                    ),
                  ),
                ],
              ),
            ),

            // Messages List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final msg = _messages[index];
                        final isMe = msg.senderId == (user?.id ?? 'demo-user');
                        return _buildMessageBubble(msg, isMe, l10n);
                      },
                    ),
            ),

            // Bottom Chat Input Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                border: Border(top: BorderSide(color: AppColors.borderLight)),
              ),
              child: Row(
                children: [
                  // Photo Attachment
                  IconButton(
                    icon: const Icon(Icons.photo_camera, color: AppColors.primaryGreen),
                    tooltip: 'Send Produce Photo',
                    onPressed: () {
                      _sendMessage(
                        customContent: 'Photo attached: harvest_sample_gradeA.jpg',
                        type: ChatMessageType.photo,
                      );
                    },
                  ),
                  // Voice Note Button
                  IconButton(
                    icon: const Icon(Icons.mic, color: AppColors.accentAmberDark),
                    tooltip: l10n.sendVoiceNote,
                    onPressed: _simulateVoiceNote,
                  ),
                  // Text Input
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: const InputDecoration(
                        hintText: 'Type negotiation message...',
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Send Button
                  IconButton(
                    icon: const Icon(Icons.send, color: AppColors.primaryGreen),
                    tooltip: 'Send Message',
                    onPressed: () => _sendMessage(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg, bool isMe, AppLocalizations l10n) {
    final displayText = msg.isTranslationActive && msg.translatedContent != null
        ? msg.translatedContent!
        : msg.content;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isMe ? AppColors.primaryGreen : AppColors.surfaceCardLight,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: Radius.circular(isMe ? 12 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 12),
          ),
          border: Border.all(
            color: isMe ? AppColors.primaryGreenDark : AppColors.borderLight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isMe)
              Text(
                msg.senderName,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreenDark,
                ),
              ),
            const SizedBox(height: 4),

            // Message Content
            if (msg.type == ChatMessageType.voiceNote)
              Row(
                children: [
                  Icon(Icons.play_circle_fill,
                      color: isMe ? Colors.white : AppColors.primaryGreen, size: 28),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      displayText,
                      style: TextStyle(
                        fontSize: 13,
                        color: isMe ? Colors.white : AppColors.textLight,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              )
            else if (msg.type == ChatMessageType.photo)
              Row(
                children: [
                  Icon(Icons.image,
                      color: isMe ? Colors.white : AppColors.primaryGreen, size: 24),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      displayText,
                      style: TextStyle(
                        fontSize: 13,
                        color: isMe ? Colors.white : AppColors.textLight,
                      ),
                    ),
                  ),
                ],
              )
            else
              Text(
                displayText,
                style: TextStyle(
                  fontSize: 15,
                  color: isMe ? Colors.white : AppColors.textLight,
                  height: 1.35,
                ),
              ),

            // Optional Translation Toggle
            if (msg.translatedContent != null) ...[
              const SizedBox(height: 6),
              InkWell(
                onTap: () => _toggleTranslation(msg.id),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.translate,
                      size: 13,
                      color: isMe ? Colors.white70 : AppColors.primaryGreen,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      msg.isTranslationActive
                          ? l10n.originalMessage
                          : l10n.toggleTranslation,
                      style: TextStyle(
                        fontSize: 11,
                        color: isMe ? Colors.white70 : AppColors.primaryGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '${msg.timestamp.hour}:${msg.timestamp.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    fontSize: 10,
                    color: isMe ? Colors.white70 : AppColors.textMutedLight,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    msg.status == MessageStatus.delivered
                        ? Icons.done_all
                        : Icons.done,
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
}
