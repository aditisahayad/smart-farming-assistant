import '../domain/chat_models.dart';

class MockChatRepository implements ChatRepository {
  final List<ChatThread> _threads = [
    ChatThread(
      threadId: 'th-101',
      linkedListingOrOrderId: 'lst-101',
      participantId: 'demo-biz-01',
      participantName: 'Kisan Agro Traders',
      cropContext: 'Sharbati Wheat (150 qtl)',
      lastMessage: ChatMessage(
        id: 'msg-01',
        threadId: 'th-101',
        senderId: 'demo-biz-01',
        senderName: 'Kisan Agro Traders',
        type: ChatMessageType.text,
        content: 'Namaste Ramesh ji, our truck can reach your farm on Thursday morning.',
        translatedContent: 'नमस्ते रमेश जी, हमारा ट्रक गुरुवार सुबह आपके खेत पर पहुंच सकता है।',
        status: MessageStatus.delivered,
        timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
      ),
      unreadCount: 1,
    ),
  ];

  final Map<String, List<ChatMessage>> _messagesByThread = {
    'th-101': [
      ChatMessage(
        id: 'msg-00',
        threadId: 'th-101',
        senderId: 'demo-farmer-01',
        senderName: 'Ramesh Patel',
        type: ChatMessageType.text,
        content: 'We have graded the wheat and packed it into 50kg gunny bags.',
        translatedContent: 'हमने गेहूं की ग्रेडिंग कर ली है और इसे 50 किलोग्राम की बोरियों में पैक कर दिया है।',
        status: MessageStatus.delivered,
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      ChatMessage(
        id: 'msg-01',
        threadId: 'th-101',
        senderId: 'demo-biz-01',
        senderName: 'Kisan Agro Traders',
        type: ChatMessageType.text,
        content: 'Namaste Ramesh ji, our truck can reach your farm on Thursday morning.',
        translatedContent: 'नमस्ते रमेश जी, हमारा ट्रक गुरुवार सुबह आपके खेत पर पहुंच सकता है।',
        status: MessageStatus.delivered,
        timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
      ),
    ],
  };

  @override
  Future<List<ChatThread>> getThreads() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.unmodifiable(_threads);
  }

  @override
  Future<List<ChatMessage>> getMessages(String threadId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.unmodifiable(_messagesByThread[threadId] ?? []);
  }

  @override
  Future<ChatMessage> sendMessage(ChatMessage message) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final list = _messagesByThread.putIfAbsent(message.threadId, () => []);
    list.add(message);
    return message;
  }

  @override
  Future<void> toggleTranslation(String messageId) async {
    for (final list in _messagesByThread.values) {
      final idx = list.indexWhere((m) => m.id == messageId);
      if (idx != -1) {
        list[idx] = list[idx].copyWith(
          isTranslationActive: !list[idx].isTranslationActive,
        );
        return;
      }
    }
  }

  @override
  Future<void> blockParticipant(String participantId) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<void> reportConversation(String threadId, String reason) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }
}
