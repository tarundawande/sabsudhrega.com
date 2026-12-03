import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/local_notification_models.dart';

class LocalNotificationRepository {
  LocalNotificationRepository({this.scopeId = 'demo_customer'});

  static const storagePrefix = 'sabsudhrega_local_notifications_v1:';
  final String scopeId;

  String get _key => '$storagePrefix$scopeId';
  String get _preferencesKey => '$_key:preferences';

  Future<List<LocalNotification>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null) return [];
    try {
      final rows = jsonDecode(raw) as List<dynamic>;
      return rows
          .map(
            (row) => LocalNotification.fromJson(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .where((row) => row.scopeId == scopeId)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } on Object {
      return [];
    }
  }

  Future<LocalNotificationPreferences> loadPreferences() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_preferencesKey);
    if (raw == null) return const LocalNotificationPreferences();
    try {
      return LocalNotificationPreferences.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } on Object {
      return const LocalNotificationPreferences();
    }
  }

  Future<LocalNotification> add({
    required LocalNotificationCategory category,
    required String title,
    required String body,
    String? jobId,
    LocalDeliveryStatus status = LocalDeliveryStatus.delivered,
  }) async {
    final row = LocalNotification(
      id: 'notice-${DateTime.now().microsecondsSinceEpoch}',
      scopeId: scopeId,
      category: category,
      title: title,
      body: body,
      createdAt: DateTime.now().toUtc(),
      status: status,
      jobId: jobId,
    );
    final rows = await load();
    await _save([row, ...rows]);
    return row;
  }

  Future<void> markRead(String id) async =>
      _update(id, (row) => row.copyWith(read: true));

  Future<void> markAllRead() async {
    final rows = await load();
    await _save(rows.map((row) => row.copyWith(read: true)).toList());
  }

  Future<void> retry(String id) async {
    await _update(
      id,
      (row) => row.copyWith(
        status: LocalDeliveryStatus.pending,
        attempts: row.attempts + 1,
      ),
    );
  }

  Future<void> setPreference(bool enabled) async {
    final current = await loadPreferences();
    await _savePreferences(current.copyWith(enabled: enabled));
  }

  Future<void> setCategoryPreference(
    LocalNotificationCategory category,
    bool enabled,
  ) async {
    final current = await loadPreferences();
    await _savePreferences(
      current.copyWith(category: category, value: enabled),
    );
  }

  Future<void> _update(
    String id,
    LocalNotification Function(LocalNotification) update,
  ) async {
    final rows = await load();
    await _save(rows.map((row) => row.id == id ? update(row) : row).toList());
  }

  Future<void> _save(List<LocalNotification> rows) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, encodeNotificationList(rows));
  }

  Future<void> _savePreferences(LocalNotificationPreferences value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_preferencesKey, jsonEncode(value.toJson()));
  }
}
