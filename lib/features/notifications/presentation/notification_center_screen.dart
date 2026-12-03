import 'package:flutter/material.dart';

import '../data/local_notification_repository.dart';
import '../domain/local_notification_models.dart';

class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({
    super.key,
    this.scopeId = 'demo_customer',
    this.title = 'Notifications',
  });

  final String scopeId;
  final String title;

  @override
  State<NotificationCenterScreen> createState() =>
      _NotificationCenterScreenState();
}

class _NotificationCenterScreenState extends State<NotificationCenterScreen> {
  late final LocalNotificationRepository _repository;
  List<LocalNotification> _items = const [];
  Object? _error;
  LocalNotificationPreferences _preferences =
      const LocalNotificationPreferences();
  LocalNotificationCategory? _filter;

  @override
  void initState() {
    super.initState();
    _repository = LocalNotificationRepository(scopeId: widget.scopeId);
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await _repository.load();
      final preferences = await _repository.loadPreferences();
      if (mounted) {
        setState(() {
          _items = items;
          _preferences = preferences;
          _error = null;
        });
      }
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  Future<void> _markRead(LocalNotification item) async {
    await _repository.markRead(item.id);
    await _load();
  }

  String _status(LocalDeliveryStatus status) => switch (status) {
    LocalDeliveryStatus.pending => 'Pending locally',
    LocalDeliveryStatus.failed => 'Failed locally',
    LocalDeliveryStatus.delivered => 'Saved locally',
  };

  @override
  Widget build(BuildContext context) {
    final visible = _items
        .where((item) => _filter == null || item.category == _filter)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          TextButton(
            onPressed: _items.any((item) => !item.read)
                ? () async {
                    await _repository.markAllRead();
                    await _load();
                  }
                : null,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (_error != null)
            Card(
              child: ListTile(
                leading: const Icon(Icons.error_outline),
                title: const Text('Could not load local notifications'),
                trailing: TextButton(
                  onPressed: _load,
                  child: const Text('Retry'),
                ),
              ),
            ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Local notification center'),
              subtitle: Text(
                'No push, email, external delivery or contact data is exposed.',
              ),
            ),
          ),
          SwitchListTile(
            title: const Text('Local notifications'),
            value: _preferences.enabled,
            onChanged: (value) async {
              await _repository.setPreference(value);
              await _load();
            },
          ),
          ExpansionTile(
            title: const Text('Category preferences'),
            children: [
              for (final category in LocalNotificationCategory.values)
                SwitchListTile(
                  dense: true,
                  title: Text(category.name),
                  value: _preferences.isEnabled(category),
                  onChanged: _preferences.enabled
                      ? (value) async {
                          await _repository.setCategoryPreference(
                            category,
                            value,
                          );
                          await _load();
                        }
                      : null,
                ),
            ],
          ),
          Wrap(
            spacing: 6,
            children: [
              FilterChip(
                label: const Text('All'),
                selected: _filter == null,
                onSelected: (_) => setState(() => _filter = null),
              ),
              for (final category in LocalNotificationCategory.values)
                FilterChip(
                  label: Text(category.name),
                  selected: _filter == category,
                  onSelected: (_) => setState(() => _filter = category),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (visible.isEmpty)
            const Card(
              child: ListTile(
                title: Text('No local notifications'),
                subtitle: Text('Events from this account will appear here.'),
              ),
            ),
          for (final item in visible)
            Card(
              child: ListTile(
                leading: Icon(
                  item.read
                      ? Icons.notifications_none
                      : Icons.notifications_active,
                ),
                title: Text(
                  item.title,
                  style: TextStyle(
                    fontWeight: item.read ? FontWeight.normal : FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  '${item.body}\n${item.category.name} · ${_status(item.status)}',
                ),
                isThreeLine: true,
                onTap: item.read ? null : () => _markRead(item),
                trailing: item.status == LocalDeliveryStatus.failed
                    ? TextButton(
                        onPressed: () async {
                          await _repository.retry(item.id);
                          await _load();
                        },
                        child: const Text('Retry'),
                      )
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}
