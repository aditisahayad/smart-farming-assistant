enum MessageStatus { queued, sent, delivered, failed }

enum ChatMessageType { text, voiceNote, photo, orderStatusUpdate }

class ChatMessage {
  final String id;
  final String threadId;
  final String senderId;
  final String senderName;
  final ChatMessageType type;
  final String content; // Text or file/audio path
  final String? translatedContent;
  final bool isTranslationActive;
  final MessageStatus status;
  final DateTime timestamp;

  const ChatMessage({
    required this.id,
    required this.threadId,
    required this.senderId,
    required this.senderName,
    required this.type,
    required this.content,
    this.translatedContent,
    this.isTranslationActive = false,
    required this.status,
    required this.timestamp,
  });

  ChatMessage copyWith({
    bool? isTranslationActive,
    MessageStatus? status,
  }) {
    return ChatMessage(
      id: id,
      threadId: threadId,
      senderId: senderId,
      senderName: senderName,
      type: type,
      content: content,
      translatedContent: translatedContent ?? this.translatedContent,
      isTranslationActive: isTranslationActive ?? this.isTranslationActive,
      status: status ?? this.status,
      timestamp: timestamp,
    );
  }
}

class ChatThread {
  final String threadId;
  final String linkedListingOrOrderId;
  final String participantId;
  final String participantName;
  final String cropContext;
  final ChatMessage lastMessage;
  final int unreadCount;
  final bool isBlocked;

  const ChatThread({
    required this.threadId,
    required this.linkedListingOrOrderId,
    required this.participantId,
    required this.participantName,
    required this.cropContext,
    required this.lastMessage,
    this.unreadCount = 0,
    this.isBlocked = false,
  });
}

abstract class ChatRepository {
  Future<List<ChatThread>> getThreads();
  Future<List<ChatMessage>> getMessages(String threadId);
  Future<ChatMessage> sendMessage(ChatMessage message);
  Future<void> toggleTranslation(String messageId);
  Future<void> blockParticipant(String participantId);
  Future<void> reportConversation(String threadId, String reason);
}
