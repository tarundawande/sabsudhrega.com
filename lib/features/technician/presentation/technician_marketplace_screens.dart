import 'package:flutter/material.dart';

import '../../customer/data/marketplace_store.dart';
import '../data/technician_marketplace_repository.dart';
import '../domain/technician_marketplace_models.dart';

String _t(BuildContext context, String en, String hi) =>
    Localizations.localeOf(context).languageCode == 'hi' ? hi : en;

class TechnicianLeadsScreen extends StatefulWidget {
  const TechnicianLeadsScreen({super.key, required this.identity});
  final TechnicianIdentity identity;

  @override
  State<TechnicianLeadsScreen> createState() => _TechnicianLeadsScreenState();
}

class _TechnicianLeadsScreenState extends State<TechnicianLeadsScreen> {
  late final DemoTechnicianMarketplaceRepository repository;
  late Future<List<TechnicianLead>> future;

  @override
  void initState() {
    super.initState();
    repository = DemoTechnicianMarketplaceRepository(identity: widget.identity);
    future = repository.leads();
  }

  void refresh() => setState(() => future = repository.leads());

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_t(context, 'Lead inbox', 'लीड इनबॉक्स')),
      actions: [
        IconButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  TechnicianLeadHistoryScreen(identity: widget.identity),
            ),
          ),
          icon: const Icon(Icons.history),
        ),
        IconButton(onPressed: refresh, icon: const Icon(Icons.refresh)),
      ],
    ),
    body: FutureBuilder<List<TechnicianLead>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final leads = snapshot.data ?? const <TechnicianLead>[];
        if (leads.isEmpty) {
          return _TechnicianEmpty(
            icon: Icons.inbox_outlined,
            title: _t(context, 'No live leads', 'कोई सक्रिय लीड नहीं'),
            message: _t(
              context,
              'Eligible customer requirements will appear here. Contact details stay protected until acceptance.',
              'पात्र ग्राहक आवश्यकताएँ यहाँ दिखेंगी। स्वीकार करने तक संपर्क विवरण सुरक्षित रहेंगे।',
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: leads.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) => _LeadCard(
            lead: leads[index],
            onRespond: (action) async {
              try {
                await repository.respond(leads[index], action);
                if (context.mounted) refresh();
              } on Object catch (error) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(error.toString())));
                }
              }
            },
          ),
        );
      },
    ),
  );
}

class TechnicianLeadHistoryScreen extends StatelessWidget {
  const TechnicianLeadHistoryScreen({super.key, required this.identity});
  final TechnicianIdentity identity;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_t(context, 'Lead history', 'लीड इतिहास'))),
    body: FutureBuilder<List<TechnicianLead>>(
      future: DemoTechnicianMarketplaceRepository(identity: identity).history(),
      builder: (context, snapshot) {
        final rows = snapshot.data ?? const <TechnicianLead>[];
        if (rows.isEmpty) {
          return Center(
            child: Text(
              _t(
                context,
                'No lead history yet.',
                'अभी कोई लीड इतिहास नहीं है।',
              ),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: rows.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final lead = rows[index];
            final event = lead.requirement.history.lastWhere(
              (item) => item['provider'] == identity.providerId,
              orElse: () => const <String, dynamic>{},
            );
            return ListTile(
              title: Text(lead.requirement.input.title),
              subtitle: Text(
                '${lead.requirement.input.area} · ${event['code'] ?? 'closed'}',
              ),
            );
          },
        );
      },
    ),
  );
}

class _LeadCard extends StatelessWidget {
  const _LeadCard({required this.lead, required this.onRespond});
  final TechnicianLead lead;
  final Future<void> Function(LeadAction) onRespond;

  @override
  Widget build(BuildContext context) {
    final input = lead.requirement.input;
    final channels = input.channels.map((channel) => channel.name).join(' · ');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    input.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Chip(label: Text(lead.isDirect ? 'Direct' : 'Open')),
              ],
            ),
            Text('${input.category} · ${input.subcategory}'),
            const SizedBox(height: 4),
            Text('${input.area} · ${input.when}'),
            const SizedBox(height: 4),
            Text(
              _t(
                context,
                'Customer contact is protected until acceptance.',
                'स्वीकार करने तक ग्राहक संपर्क सुरक्षित है।',
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              _t(context, 'Consent: ', 'सहमति: ') + channels,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(
                  onPressed: () => onRespond(LeadAction.accept),
                  child: Text(_t(context, 'Accept', 'स्वीकार करें')),
                ),
                OutlinedButton(
                  onPressed: () => onRespond(LeadAction.decline),
                  child: Text(_t(context, 'Decline', 'अस्वीकार करें')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class TechnicianJobsLifecycleScreen extends StatefulWidget {
  const TechnicianJobsLifecycleScreen({super.key, required this.identity});
  final TechnicianIdentity identity;

  @override
  State<TechnicianJobsLifecycleScreen> createState() =>
      _TechnicianJobsLifecycleScreenState();
}

class TechnicianChatInboxScreen extends StatefulWidget {
  const TechnicianChatInboxScreen({super.key, required this.identity});
  final TechnicianIdentity identity;

  @override
  State<TechnicianChatInboxScreen> createState() =>
      _TechnicianChatInboxScreenState();
}

class _TechnicianChatInboxScreenState extends State<TechnicianChatInboxScreen> {
  late final DemoTechnicianMarketplaceRepository repository;
  late Future<List<MarketplaceTechnicianJob>> future;

  @override
  void initState() {
    super.initState();
    repository = DemoTechnicianMarketplaceRepository(identity: widget.identity);
    future = repository.jobs();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_t(context, 'Job conversations', 'कार्य बातचीत')),
    ),
    body: FutureBuilder<List<MarketplaceTechnicianJob>>(
      future: future,
      builder: (context, snapshot) {
        final jobs = snapshot.data ?? const <MarketplaceTechnicianJob>[];
        final messageable = jobs.where((job) => job.contactGranted).toList();
        if (messageable.isEmpty) {
          return _TechnicianEmpty(
            icon: Icons.chat_bubble_outline,
            title: _t(
              context,
              'No authorized job chats',
              'कोई अधिकृत कार्य चैट नहीं',
            ),
            message: _t(
              context,
              'A job-specific conversation appears only after acceptance and selected message consent.',
              'स्वीकृति और संदेश सहमति के बाद ही कार्य-विशिष्ट बातचीत दिखाई देगी।',
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: messageable.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final job = messageable[index];
            final events = job.requirement.events(JobAction.message).length;
            return Card(
              child: ListTile(
                leading: const Icon(Icons.forum_outlined),
                title: Text(job.requirement.input.title),
                subtitle: Text(
                  '${job.requirement.input.area} · $events local message(s)',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TechnicianJobChatScreen(
                        job: job,
                        repository: repository,
                      ),
                    ),
                  );
                  if (mounted) setState(() => future = repository.jobs());
                },
              ),
            );
          },
        );
      },
    ),
  );
}

class TechnicianJobChatScreen extends StatefulWidget {
  const TechnicianJobChatScreen({
    super.key,
    required this.job,
    required this.repository,
  });
  final MarketplaceTechnicianJob job;
  final DemoTechnicianMarketplaceRepository repository;

  @override
  State<TechnicianJobChatScreen> createState() =>
      _TechnicianJobChatScreenState();
}

class _TechnicianJobChatScreenState extends State<TechnicianJobChatScreen> {
  final _controller = TextEditingController();
  late MarketplaceTechnicianJob job;

  @override
  void initState() {
    super.initState();
    job = widget.job;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_controller.text.trim().isEmpty) return;
    try {
      job = await widget.repository.perform(
        job,
        JobAction.message,
        text: _controller.text.trim(),
      );
      _controller.clear();
      if (mounted) setState(() {});
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = job.requirement.events(JobAction.message).toList();
    return Scaffold(
      appBar: AppBar(title: Text(job.requirement.input.title)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Requirement-scoped local conversation. Contact access remains limited to selected consent channels.',
                ),
                const SizedBox(height: 12),
                for (final message in messages)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Card(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(message['text'] as String? ?? ''),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Message customer',
                      ),
                    ),
                  ),
                  IconButton(onPressed: _send, icon: const Icon(Icons.send)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TechnicianJobsLifecycleScreenState
    extends State<TechnicianJobsLifecycleScreen> {
  late final DemoTechnicianMarketplaceRepository repository;
  late Future<List<MarketplaceTechnicianJob>> future;

  @override
  void initState() {
    super.initState();
    repository = DemoTechnicianMarketplaceRepository(identity: widget.identity);
    future = repository.jobs();
  }

  void refresh() => setState(() => future = repository.jobs());

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_t(context, 'Jobs', 'कार्य')),
      actions: [
        IconButton(onPressed: refresh, icon: const Icon(Icons.refresh)),
      ],
    ),
    body: FutureBuilder<List<MarketplaceTechnicianJob>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final jobs = snapshot.data ?? const <MarketplaceTechnicianJob>[];
        if (jobs.isEmpty) {
          return _TechnicianEmpty(
            icon: Icons.work_outline,
            title: _t(context, 'No accepted jobs', 'कोई स्वीकृत कार्य नहीं'),
            message: _t(
              context,
              'Accepted marketplace requirements will become jobs here.',
              'स्वीकृत मार्केटप्लेस आवश्यकताएँ यहाँ कार्य बनेंगी।',
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: jobs.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) => _JobCard(
            job: jobs[index],
            repository: repository,
            onChanged: refresh,
          ),
        );
      },
    ),
  );
}

class _JobCard extends StatelessWidget {
  const _JobCard({
    required this.job,
    required this.repository,
    required this.onChanged,
  });
  final MarketplaceTechnicianJob job;
  final DemoTechnicianMarketplaceRepository repository;
  final VoidCallback onChanged;

  Future<void> _perform(BuildContext context, JobAction action) async {
    final text = action == JobAction.workReport || action == JobAction.message
        ? await _note(context)
        : null;
    if ((action == JobAction.workReport || action == JobAction.message) &&
        (text == null || text.isEmpty)) {
      return;
    }
    if (!context.mounted) return;
    final quote = action == JobAction.issueQuote ? await _quote(context) : null;
    if (action == JobAction.issueQuote && quote == null) return;
    try {
      await repository.perform(
        job,
        action,
        text: text ?? '',
        slot: action == JobAction.proposeSlot
            ? DateTime.now().add(const Duration(days: 1))
            : null,
        visitPaise: quote?[0],
        labourPaise: quote?[1],
        partsPaise: quote?[2],
        expiryDays: quote?[3],
      );
      onChanged();
    } on Object catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<String?> _note(BuildContext context) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(
          _t(dialog, 'Message or work report', 'संदेश या कार्य रिपोर्ट'),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: _t(dialog, 'Findings and notes', 'निष्कर्ष और नोट्स'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(_t(dialog, 'Cancel', 'रद्द करें')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, controller.text.trim()),
            child: Text(_t(dialog, 'Save', 'सहेजें')),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<List<int>?> _quote(BuildContext context) async {
    final controllers = [
      TextEditingController(text: '150'),
      TextEditingController(text: '600'),
      TextEditingController(text: '0'),
      TextEditingController(text: '3'),
    ];
    final result = await showDialog<List<int>>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(_t(dialog, 'Quote revision', 'कोटेशन संशोधन')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final entry in [
              ('Visit fee (₹)', controllers[0]),
              ('Labour (₹)', controllers[1]),
              ('Parts (₹)', controllers[2]),
              ('Valid for days', controllers[3]),
            ])
              TextField(
                controller: entry.$2,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: entry.$1),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(_t(dialog, 'Cancel', 'रद्द करें')),
          ),
          FilledButton(
            onPressed: () {
              final values = controllers
                  .map((c) => int.tryParse(c.text) ?? -1)
                  .toList();
              if (values.any((value) => value < 0) || values[3] == 0) return;
              Navigator.pop(dialog, values);
            },
            child: Text(_t(dialog, 'Issue quote', 'कोटेशन भेजें')),
          ),
        ],
      ),
    );
    for (final controller in controllers) {
      controller.dispose();
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final input = job.requirement.input;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              input.title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text('${input.category} · ${input.subcategory} · ${input.area}'),
            const SizedBox(height: 4),
            Text(_jobLabel(context, job.viewState)),
            if (job.contactGranted)
              Text(
                _t(context, 'Authorized channels: ', 'अनुमत माध्यम: ') +
                    input.channels.map((channel) => channel.name).join(' · '),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                if (job.viewState == TechnicianJobViewState.awaitingQuotation)
                  FilledButton(
                    onPressed: () => _perform(context, JobAction.issueQuote),
                    child: Text(
                      _t(context, 'Prepare quote', 'कोटेशन तैयार करें'),
                    ),
                  ),
                if (job.viewState == TechnicianJobViewState.quotationIssued &&
                    job.contactGranted)
                  OutlinedButton(
                    onPressed: () => _perform(context, JobAction.message),
                    child: Text(
                      _t(context, 'Message customer', 'ग्राहक को संदेश'),
                    ),
                  ),
                if (job.viewState == TechnicianJobViewState.awaitingBooking)
                  OutlinedButton(
                    onPressed: () => _perform(context, JobAction.proposeSlot),
                    child: Text(
                      _t(context, 'Propose slot', 'समय प्रस्तावित करें'),
                    ),
                  ),
                if (job.viewState == TechnicianJobViewState.scheduled)
                  FilledButton(
                    onPressed: () => _perform(context, JobAction.startWork),
                    child: Text(_t(context, 'Start work', 'काम शुरू करें')),
                  ),
                if (job.viewState == TechnicianJobViewState.working)
                  FilledButton(
                    onPressed: () => _perform(context, JobAction.workReport),
                    child: Text(
                      _t(context, 'Submit report', 'रिपोर्ट जमा करें'),
                    ),
                  ),
                if (job.viewState == TechnicianJobViewState.awaitingCompletion)
                  OutlinedButton(
                    onPressed: () => _perform(context, JobAction.message),
                    child: Text(_t(context, 'Send update', 'अपडेट भेजें')),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _jobLabel(BuildContext context, TechnicianJobViewState state) =>
    switch (state) {
      TechnicianJobViewState.awaitingQuotation => _t(
        context,
        'Awaiting quotation',
        'कोटेशन लंबित',
      ),
      TechnicianJobViewState.quotationIssued => _t(
        context,
        'Quotation sent; customer action required',
        'कोटेशन भेजा गया; ग्राहक की कार्रवाई लंबित',
      ),
      TechnicianJobViewState.awaitingBooking => _t(
        context,
        'Awaiting booking confirmation',
        'बुकिंग पुष्टि लंबित',
      ),
      TechnicianJobViewState.scheduled => _t(context, 'Scheduled', 'निर्धारित'),
      TechnicianJobViewState.working => _t(
        context,
        'Work in progress',
        'काम जारी है',
      ),
      TechnicianJobViewState.awaitingCompletion => _t(
        context,
        'Report awaiting customer acknowledgement',
        'ग्राहक की पुष्टि लंबित',
      ),
      TechnicianJobViewState.completed => _t(context, 'Completed', 'पूरा हुआ'),
      TechnicianJobViewState.cancelled => _t(context, 'Closed', 'बंद'),
    };

class _TechnicianEmpty extends StatelessWidget {
  const _TechnicianEmpty({
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title;
  final String message;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 44),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
