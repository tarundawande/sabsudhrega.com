import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/corporate_conversation_models.dart';

class CorporateConversationRepository {
  CorporateConversationRepository({this.organizationId = 'demo_corporate'});

  static const storagePrefix = 'sabsudhrega_corporate_conversations_v1:';
  final String organizationId;
  String get _key => '$storagePrefix$organizationId';

  Future<List<CorporateConversation>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .map(
            (row) => CorporateConversation.fromJson(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .where(
            (conversation) => conversation.organizationId == organizationId,
          )
          .toList();
    } on Object {
      return [];
    }
  }

  Future<CorporateConversation> ensureConversation({
    required String jobId,
    required String providerLabel,
  }) async {
    final rows = await load();
    final existing = rows.where((row) => row.jobId == jobId).firstOrNull;
    if (existing != null) return existing;
    final conversation = CorporateConversation(
      id: 'conversation-${DateTime.now().microsecondsSinceEpoch}',
      organizationId: organizationId,
      jobId: jobId,
      providerLabel: providerLabel,
      messages: const [],
    );
    await _save([conversation, ...rows]);
    return conversation;
  }

  Future<CorporateConversation> send(
    String conversationId,
    String text, {
    bool failed = false,
  }) async {
    final rows = await load();
    final index = rows.indexWhere((row) => row.id == conversationId);
    if (index < 0) {
      throw StateError('Conversation is not in this organization.');
    }
    final message = CorporateConversationMessage(
      id: 'message-${DateTime.now().microsecondsSinceEpoch}',
      text: text,
      createdAt: DateTime.now().toUtc(),
      outboxStatus: failed
          ? CorporateOutboxStatus.failed
          : CorporateOutboxStatus.pending,
    );
    final updated = rows[index].copyWith(
      messages: [...rows[index].messages, message],
    );
    rows[index] = updated;
    await _save(rows);
    return updated;
  }

  Future<CorporateConversation> retry(
    String conversationId,
    String messageId,
  ) async {
    final rows = await load();
    final index = rows.indexWhere((row) => row.id == conversationId);
    if (index < 0) {
      throw StateError('Conversation is not in this organization.');
    }
    final updated = rows[index].copyWith(
      messages: [
        for (final message in rows[index].messages)
          if (message.id == messageId)
            message.copyWith(
              outboxStatus: CorporateOutboxStatus.pending,
              attempts: message.attempts + 1,
            )
          else
            message,
      ],
    );
    rows[index] = updated;
    await _save(rows);
    return updated;
  }

  Future<void> _save(List<CorporateConversation> rows) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, encodeCorporateConversations(rows));
  }
}
