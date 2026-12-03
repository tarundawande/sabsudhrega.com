import 'dart:convert';

enum LocalNotificationCategory {
  service,
  marketplace,
  finance,
  organization,
  support,
}

enum LocalDeliveryStatus { pending, failed, delivered }

class LocalNotification {
  const LocalNotification({
    required this.id,
    required this.scopeId,
    required this.category,
    required this.title,
    required this.body,
    required this.createdAt,
    this.read = false,
    this.status = LocalDeliveryStatus.delivered,
    this.attempts = 0,
    this.jobId,
  });

  final String id;
  final String scopeId;
  final LocalNotificationCategory category;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool read;
  final LocalDeliveryStatus status;
  final int attempts;
  final String? jobId;

  LocalNotification copyWith({
    bool? read,
    LocalDeliveryStatus? status,
    int? attempts,
  }) => LocalNotification(
    id: id,
    scopeId: scopeId,
    category: category,
    title: title,
    body: body,
    createdAt: createdAt,
    read: read ?? this.read,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    jobId: jobId,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'scopeId': scopeId,
    'category': category.name,
    'title': title,
    'body': body,
    'createdAt': createdAt.toIso8601String(),
    'read': read,
    'status': status.name,
    'attempts': attempts,
    'jobId': jobId,
  };

  factory LocalNotification.fromJson(Map<String, dynamic> json) =>
      LocalNotification(
        id: json['id'] as String,
        scopeId: json['scopeId'] as String,
        category: LocalNotificationCategory.values.byName(
          json['category'] as String,
        ),
        title: json['title'] as String,
        body: json['body'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        read: json['read'] as bool? ?? false,
        status: LocalDeliveryStatus.values.byName(
          json['status'] as String? ?? LocalDeliveryStatus.delivered.name,
        ),
        attempts: json['attempts'] as int? ?? 0,
        jobId: json['jobId'] as String?,
      );
}

class LocalNotificationPreferences {
  const LocalNotificationPreferences({
    this.enabled = true,
    this.categories = const {},
  });

  final bool enabled;
  final Map<LocalNotificationCategory, bool> categories;

  bool isEnabled(LocalNotificationCategory category) =>
      enabled && (categories[category] ?? true);

  LocalNotificationPreferences copyWith({
    bool? enabled,
    LocalNotificationCategory? category,
    bool? value,
  }) {
    final next = {...categories};
    if (category != null && value != null) next[category] = value;
    return LocalNotificationPreferences(
      enabled: enabled ?? this.enabled,
      categories: next,
    );
  }

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'categories': {
      for (final entry in categories.entries) entry.key.name: entry.value,
    },
  };

  factory LocalNotificationPreferences.fromJson(Map<String, dynamic> json) =>
      LocalNotificationPreferences(
        enabled: json['enabled'] as bool? ?? true,
        categories: {
          for (final entry in (json['categories'] as Map? ?? {}).entries)
            LocalNotificationCategory.values.byName(entry.key as String):
                entry.value as bool,
        },
      );
}

String encodeNotificationList(Iterable<LocalNotification> values) =>
    jsonEncode(values.map((value) => value.toJson()).toList());
