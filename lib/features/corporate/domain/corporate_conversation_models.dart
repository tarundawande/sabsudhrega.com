import 'dart:convert';

enum CorporateOutboxStatus { pending, failed, sentLocally }

class CorporateConversationMessage {
  const CorporateConversationMessage({
    required this.id,
    required this.text,
    required this.createdAt,
    required this.outboxStatus,
    this.mine = true,
    this.attempts = 0,
  });

  final String id;
  final String text;
  final DateTime createdAt;
  final CorporateOutboxStatus outboxStatus;
  final bool mine;
  final int attempts;

  CorporateConversationMessage copyWith({
    CorporateOutboxStatus? outboxStatus,
    int? attempts,
  }) => CorporateConversationMessage(
    id: id,
    text: text,
    createdAt: createdAt,
    outboxStatus: outboxStatus ?? this.outboxStatus,
    mine: mine,
    attempts: attempts ?? this.attempts,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'createdAt': createdAt.toIso8601String(),
    'outboxStatus': outboxStatus.name,
    'mine': mine,
    'attempts': attempts,
  };

  factory CorporateConversationMessage.fromJson(Map<String, dynamic> json) =>
      CorporateConversationMessage(
        id: json['id'] as String,
        text: json['text'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        outboxStatus: CorporateOutboxStatus.values.byName(
          json['outboxStatus'] as String,
        ),
        mine: json['mine'] as bool? ?? true,
        attempts: json['attempts'] as int? ?? 0,
      );
}

class CorporateConversation {
  const CorporateConversation({
    required this.id,
    required this.organizationId,
    required this.jobId,
    required this.providerLabel,
    required this.messages,
  });

  final String id;
  final String organizationId;
  final String jobId;
  final String providerLabel;
  final List<CorporateConversationMessage> messages;

  CorporateConversation copyWith({
    List<CorporateConversationMessage>? messages,
  }) => CorporateConversation(
    id: id,
    organizationId: organizationId,
    jobId: jobId,
    providerLabel: providerLabel,
    messages: messages ?? this.messages,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'organizationId': organizationId,
    'jobId': jobId,
    'providerLabel': providerLabel,
    'messages': messages.map((message) => message.toJson()).toList(),
  };

  factory CorporateConversation.fromJson(Map<String, dynamic> json) =>
      CorporateConversation(
        id: json['id'] as String,
        organizationId: json['organizationId'] as String,
        jobId: json['jobId'] as String,
        providerLabel: json['providerLabel'] as String,
        messages: (json['messages'] as List<dynamic>? ?? const [])
            .map(
              (message) => CorporateConversationMessage.fromJson(
                Map<String, dynamic>.from(message as Map),
              ),
            )
            .toList(),
      );
}

String encodeCorporateConversations(Iterable<CorporateConversation> values) =>
    jsonEncode(values.map((value) => value.toJson()).toList());
