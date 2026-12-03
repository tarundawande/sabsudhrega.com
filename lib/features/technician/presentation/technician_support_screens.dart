import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TechnicianNotificationsScreen extends StatefulWidget {
  const TechnicianNotificationsScreen({super.key, this.accountId});
  final String? accountId;

  @override
  State<TechnicianNotificationsScreen> createState() =>
      _TechnicianNotificationsScreenState();
}

class _TechnicianNotificationsScreenState
    extends State<TechnicianNotificationsScreen> {
  bool leads = true;
  bool jobs = true;
  bool payments = false;
  bool _read = false;

  String get _id => widget.accountId ?? 'demo_technician';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      leads =
          preferences.getBool('technician_notifications:$_id:leads') ?? true;
      jobs = preferences.getBool('technician_notifications:$_id:jobs') ?? true;
      payments =
          preferences.getBool('technician_notifications:$_id:payments') ??
          false;
      _read =
          preferences.getBool('technician_notifications:$_id:read') ?? false;
    });
  }

  Future<void> _save(String key, bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('technician_notifications:$_id:$key', value);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Notifications')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Card(
          child: ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Local notification inbox'),
            subtitle: Text(
              'Delivery, push and email outbox state require the backend.',
            ),
          ),
        ),
        SwitchListTile(
          title: const Text('New lead offers'),
          value: leads,
          onChanged: (value) {
            setState(() => leads = value);
            _save('leads', value);
          },
        ),
        SwitchListTile(
          title: const Text('Job updates'),
          value: jobs,
          onChanged: (value) {
            setState(() => jobs = value);
            _save('jobs', value);
          },
        ),
        SwitchListTile(
          title: const Text('Payment reminders'),
          value: payments,
          onChanged: (value) {
            setState(() => payments = value);
            _save('payments', value);
          },
        ),
        const Divider(),
        ListTile(
          leading: Icon(
            _read ? Icons.mark_email_read : Icons.mark_email_unread,
          ),
          title: Text(
            _read
                ? 'All local updates read'
                : 'Local updates have not been reviewed',
          ),
          trailing: TextButton(
            onPressed: () {
              setState(() => _read = true);
              _save('read', true);
            },
            child: const Text('Mark read'),
          ),
        ),
      ],
    ),
  );
}

class TechnicianSupportScreen extends StatefulWidget {
  const TechnicianSupportScreen({super.key, this.accountId});
  final String? accountId;

  @override
  State<TechnicianSupportScreen> createState() =>
      _TechnicianSupportScreenState();
}

class _TechnicianSupportScreenState extends State<TechnicianSupportScreen> {
  final _subject = TextEditingController();
  final _details = TextEditingController();
  List<Map<String, dynamic>> cases = const [];

  String get _key =>
      'technician_support:${widget.accountId ?? 'demo_technician'}';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _subject.dispose();
    _details.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (!mounted || raw == null) return;
    try {
      final value = jsonDecode(raw);
      if (value is List) {
        setState(
          () => cases = [
            for (final row in value)
              if (row is Map) row.cast<String, dynamic>(),
          ],
        );
      }
    } on Object {
      // Malformed local support data is treated as empty.
    }
  }

  Future<void> _submit() async {
    if (_subject.text.trim().isEmpty || _details.text.trim().length < 8) return;
    final next = [
      ...cases,
      <String, dynamic>{
        'id': 'case-${DateTime.now().microsecondsSinceEpoch}',
        'subject': _subject.text.trim(),
        'details': _details.text.trim(),
        'status': 'local draft',
        'createdAt': DateTime.now().toUtc().toIso8601String(),
      },
    ];
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, jsonEncode(next));
    if (!mounted) return;
    setState(() {
      cases = next;
      _subject.clear();
      _details.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Support case saved locally; no external ticket was opened.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Help & support')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Describe a Technician issue or complaint. This is a local demo case until support APIs exist.',
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _subject,
          decoration: const InputDecoration(labelText: 'Subject'),
        ),
        TextField(
          controller: _details,
          minLines: 3,
          maxLines: 6,
          decoration: const InputDecoration(labelText: 'Details'),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.send_outlined),
          label: const Text('Save complaint locally'),
        ),
        const SizedBox(height: 18),
        for (final item in cases)
          Card(
            child: ListTile(
              title: Text(item['subject'] as String? ?? ''),
              subtitle: Text('${item['status']} · ${item['details']}'),
            ),
          ),
        if (cases.isEmpty) const Text('No local support cases yet.'),
      ],
    ),
  );
}
