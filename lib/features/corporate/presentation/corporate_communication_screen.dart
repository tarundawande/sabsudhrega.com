import 'package:flutter/material.dart';

import '../data/corporate_conversation_repository.dart';
import '../domain/corporate_conversation_models.dart';
import '../../notifications/data/local_notification_repository.dart';
import '../../notifications/domain/local_notification_models.dart';

class CorporateCommunicationScreen extends StatefulWidget {
  const CorporateCommunicationScreen({
    super.key,
    this.organizationId = 'demo_corporate',
  });

  final String organizationId;

  @override
  State<CorporateCommunicationScreen> createState() =>
      _CorporateCommunicationScreenState();
}

class _CorporateCommunicationScreenState
    extends State<CorporateCommunicationScreen> {
  late final CorporateConversationRepository _repository;
  List<CorporateConversation> _conversations = const [];
  final _jobController = TextEditingController();
  final _providerController = TextEditingController();
  final _messageController = TextEditingController();
  CorporateConversation? _selected;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _repository = CorporateConversationRepository(
      organizationId: widget.organizationId,
    );
    _load();
  }

  @override
  void dispose() {
    _jobController.dispose();
    _providerController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final rows = await _repository.load();
      if (mounted) {
        setState(() {
          _conversations = rows;
          _error = null;
          if (_selected != null) {
            _selected = rows
                .where((row) => row.id == _selected!.id)
                .firstOrNull;
          }
        });
      }
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  Future<void> _create() async {
    if (_jobController.text.trim().isEmpty ||
        _providerController.text.trim().isEmpty) {
      return;
    }
    final conversation = await _repository.ensureConversation(
      jobId: _jobController.text.trim(),
      providerLabel: _providerController.text.trim(),
    );
    _jobController.clear();
    _providerController.clear();
    if (mounted) setState(() => _selected = conversation);
    await _load();
  }

  Future<void> _send() async {
    if (_selected == null || _messageController.text.trim().isEmpty) return;
    final text = _messageController.text.trim();
    _messageController.clear();
    await _repository.send(_selected!.id, text);
    await LocalNotificationRepository(scopeId: widget.organizationId).add(
      category: LocalNotificationCategory.service,
      title: 'Local message saved',
      body: 'The job-scoped message was added to the organization outbox.',
      jobId: _selected!.jobId,
      status: LocalDeliveryStatus.pending,
    );
    await _load();
  }

  String _status(CorporateOutboxStatus status) => switch (status) {
    CorporateOutboxStatus.pending => 'Pending locally',
    CorporateOutboxStatus.failed => 'Failed locally',
    CorporateOutboxStatus.sentLocally => 'Saved locally',
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Corporate communication')),
    body: ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (_error != null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.error_outline),
              title: const Text('Could not load local conversations'),
              trailing: TextButton(
                onPressed: _load,
                child: const Text('Retry'),
              ),
            ),
          ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Job-scoped local history'),
            subtitle: Text(
              'Provider contact and external delivery are not available in this demo.',
            ),
          ),
        ),
        TextField(
          controller: _jobController,
          decoration: const InputDecoration(labelText: 'Job or requirement ID'),
        ),
        TextField(
          controller: _providerController,
          decoration: const InputDecoration(labelText: 'Provider label'),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _create,
            icon: const Icon(Icons.add),
            label: const Text('Add job conversation'),
          ),
        ),
        for (final conversation in _conversations)
          ListTile(
            leading: const Icon(Icons.work_outline),
            title: Text(conversation.providerLabel),
            subtitle: Text(
              'Job ${conversation.jobId} · ${conversation.messages.length} local messages',
            ),
            selected: _selected?.id == conversation.id,
            onTap: () => setState(() => _selected = conversation),
          ),
        if (_selected != null) ...[
          const Divider(),
          Text(
            'Job ${_selected!.jobId}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final message in _selected!.messages)
            ListTile(
              title: Text(message.text),
              subtitle: Text(_status(message.outboxStatus)),
              trailing: message.outboxStatus == CorporateOutboxStatus.failed
                  ? TextButton(
                      onPressed: () async {
                        await _repository.retry(_selected!.id, message.id);
                        await _load();
                      },
                      child: const Text('Retry'),
                    )
                  : null,
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  decoration: const InputDecoration(labelText: 'Local message'),
                ),
              ),
              IconButton(onPressed: _send, icon: const Icon(Icons.send)),
            ],
          ),
        ],
      ],
    ),
  );
}
