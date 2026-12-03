class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.isMe,
    required this.time,
  });

  final String text;
  final bool isMe;
  final String time;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'text': text,
    'isMe': isMe,
    'time': time,
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    text: json['text'] as String? ?? '',
    isMe: json['isMe'] as bool? ?? false,
    time: json['time'] as String? ?? '',
  );
}

class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.name,
    required this.type,
    required this.lastMessage,
    required this.time,
    this.unreadCount = 0,
    this.messages = const <ChatMessage>[],
  });

  final String id;
  final String name;
  final String type;
  final String lastMessage;
  final String time;
  final int unreadCount;
  final List<ChatMessage> messages;

  ChatConversation copyWith({
    String? lastMessage,
    String? time,
    int? unreadCount,
    List<ChatMessage>? messages,
  }) => ChatConversation(
    id: id,
    name: name,
    type: type,
    lastMessage: lastMessage ?? this.lastMessage,
    time: time ?? this.time,
    unreadCount: unreadCount ?? this.unreadCount,
    messages: messages ?? this.messages,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'type': type,
    'lastMessage': lastMessage,
    'time': time,
    'unreadCount': unreadCount,
    'messages': messages.map((message) => message.toJson()).toList(),
  };

  factory ChatConversation.fromJson(Map<String, dynamic> json) {
    final rawMessages = json['messages'];
    return ChatConversation(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? '',
      lastMessage: json['lastMessage'] as String? ?? '',
      time: json['time'] as String? ?? '',
      unreadCount: json['unreadCount'] as int? ?? 0,
      messages: rawMessages is List
          ? rawMessages
                .whereType<Map<String, dynamic>>()
                .map(ChatMessage.fromJson)
                .toList()
          : const <ChatMessage>[],
    );
  }
}
