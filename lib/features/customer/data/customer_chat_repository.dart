import 'package:sabsudhrega_frontend/features/customer/domain/customer_chat_models.dart';

import 'marketplace_store.dart';

abstract class CustomerChatRepository {
  Future<List<ChatConversation>> loadConversations();
  Future<void> sendMessage(String conversationId, String text);
  Future<void> markRead(String conversationId);
  void close() {}
}

class DemoCustomerChatRepository implements CustomerChatRepository {
  const DemoCustomerChatRepository();

  @override
  Future<List<ChatConversation>> loadConversations() async {
    final store = await MarketplaceStore.current();
    if (store == null) return const [];
    final rows = await store.list();
    return [
      for (final row in rows)
        if (row.canMessage && row.matchedId != null) _conversation(store, row),
    ];
  }

  @override
  Future<void> sendMessage(String conversationId, String text) async {
    final store = await MarketplaceStore.current();
    if (store == null) return;
    final row = (await store.list())
        .where((r) => r.id == conversationId)
        .firstOrNull;
    if (row == null || !row.canMessage) return;
    await store.perform(row, JobAction.message, text: text);
  }

  @override
  Future<void> markRead(String conversationId) async {
    final store = await MarketplaceStore.current();
    if (store == null) return;
    final row = (await store.list())
        .where((r) => r.id == conversationId)
        .firstOrNull;
    if (row != null) await store.markRead(row);
  }

  @override
  void close() {}

  ChatConversation _conversation(MarketplaceStore store, Requirement row) {
    final messages = <ChatMessage>[];
    var unread = 0;
    for (var i = 0; i < row.history.length; i++) {
      final event = row.history[i];
      final code = event['code'];
      if (code != JobAction.message.name && code != JobAction.demoReply.name) {
        continue;
      }
      final message = ChatMessage(
        text: event['text'] ?? '',
        isMe: code == JobAction.message.name,
        time: event['at'].toString(),
      );
      messages.add(message);
      if (i >= row.readCount) unread++;
    }
    final provider = store.candidate(row.matchedId);
    return ChatConversation(
      id: row.id,
      name: provider?.name ?? row.matchedId!,
      type: provider?.type == ProviderChoice.company
          ? 'Service Provider Company'
          : 'Individual Technician',
      lastMessage: messages.lastOrNull?.text ?? row.input.title,
      time: messages.lastOrNull?.time ?? row.input.when.toIso8601String(),
      unreadCount: unread,
      messages: messages,
    );
  }
}
