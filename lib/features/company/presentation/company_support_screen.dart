import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../../../l10n/app_localizations.dart';
import '../data/company_local_repository.dart';
import '../domain/company_local_models.dart';
import '../../notifications/data/local_notification_repository.dart';
import '../../notifications/domain/local_notification_models.dart';

class CompanySupportScreen extends StatefulWidget {
  const CompanySupportScreen({super.key, required this.companyId});
  final String companyId;
  @override
  State<CompanySupportScreen> createState() => _CompanySupportScreenState();
}

class _CompanySupportScreenState extends State<CompanySupportScreen> {
  late final CompanyLocalRepository _repository = CompanyLocalRepository(
    companyId: widget.companyId,
  );
  late Future<List<CompanySupportTicket>> _future = _repository.loadTickets();
  void _refresh() => setState(() => _future = _repository.loadTickets());
  String _status(AppLocalizations l10n, CompanyTicketStatus status) =>
      switch (status) {
        CompanyTicketStatus.open => l10n.companyOpenStatus,
        CompanyTicketStatus.inProgress => l10n.companyInProgressStatus,
        CompanyTicketStatus.resolved => l10n.companyResolvedStatus,
        CompanyTicketStatus.closed => l10n.companyClosedStatus,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.companySupportComplaints)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        icon: const Icon(Icons.add),
        label: Text(l10n.companyNewTicket),
      ),
      body: FutureBuilder<List<CompanySupportTicket>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            if (snapshot.hasError) {
              return Center(
                child: FilledButton.icon(
                  onPressed: _refresh,
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.companyRetrySupport),
                ),
              );
            }
            return const Center(child: CircularProgressIndicator());
          }
          final tickets = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.support_agent),
                  title: Text(l10n.companyLocalSupportHistory),
                  subtitle: Text(l10n.companySupportHistoryNotice),
                ),
              ),
              if (tickets.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.companyNoSupportTickets),
                ),
              for (final ticket in tickets)
                Card(
                  child: ListTile(
                    title: Text(
                      ticket.subject,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${ticket.category} · ${_status(l10n, ticket.status)}\n${ticket.details}',
                    ),
                    isThreeLine: true,
                    onTap: () => _detail(ticket),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context)!;
    final subject = TextEditingController();
    final details = TextEditingController();
    final attachment = TextEditingController();
    var attachments = <CompanySupportAttachment>[];
    var category = 'General';
    final created = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.companyCreateSupportTicket),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: category,
                  items: [
                    DropdownMenuItem(
                      value: 'General',
                      child: Text(l10n.companyGeneral),
                    ),
                    DropdownMenuItem(
                      value: 'Complaint',
                      child: Text(l10n.companyComplaint),
                    ),
                    DropdownMenuItem(
                      value: 'Account',
                      child: Text(l10n.companyAccount),
                    ),
                    DropdownMenuItem(
                      value: 'Portfolio review',
                      child: Text(l10n.companyPortfolioReview),
                    ),
                  ],
                  onChanged: (value) =>
                      setDialogState(() => category = value ?? category),
                  decoration: InputDecoration(labelText: l10n.companyCategory),
                ),
                TextField(
                  controller: subject,
                  decoration: InputDecoration(labelText: l10n.companySubject),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () async {
                      final file = await FilePicker.pickFile();
                      if (file == null) return;
                      setDialogState(() {
                        attachments = [
                          ...attachments,
                          CompanySupportAttachment(
                            name: file.name,
                            kind: 'file metadata',
                          ),
                        ];
                      });
                    },
                    icon: const Icon(Icons.attach_file),
                    label: Text(l10n.companyChooseAttachment),
                  ),
                ),
                for (final item in attachments) Text(item.name),
                TextField(
                  controller: details,
                  minLines: 3,
                  maxLines: 5,
                  decoration: InputDecoration(labelText: l10n.companyDetails),
                ),
                TextField(
                  controller: attachment,
                  decoration: InputDecoration(
                    labelText: l10n.companyAttachmentName,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.companyCancel),
            ),
            FilledButton(
              onPressed: () async {
                if (subject.text.trim().isEmpty ||
                    details.text.trim().length < 8) {
                  return;
                }
                await _repository.createTicket(
                  subject: subject.text.trim(),
                  details: details.text.trim(),
                  category: category,
                  attachments: [
                    ...attachments,
                    if (attachment.text.trim().isNotEmpty)
                      CompanySupportAttachment(
                        name: attachment.text.trim(),
                        kind: 'file metadata',
                      ),
                  ],
                );
                if (context.mounted) Navigator.pop(context, true);
              },
              child: Text(l10n.companyCreate),
            ),
          ],
        ),
      ),
    );
    await LocalNotificationRepository(scopeId: widget.companyId).add(
      category: LocalNotificationCategory.support,
      title: l10n.companyTicketSaved,
      body: l10n.companyLocalTicketNotice,
    );
    subject.dispose();
    details.dispose();
    attachment.dispose();
    if (created == true && mounted) _refresh();
  }

  Future<void> _detail(CompanySupportTicket ticket) async {
    final l10n = AppLocalizations.of(context)!;
    final message = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(ticket.subject),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ticket.details),
              const SizedBox(height: 12),
              Text(
                '${l10n.companyStatusLabel}: ${_status(l10n, ticket.status)}',
              ),
              const SizedBox(height: 12),
              Text(
                l10n.companyConversation,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              if (ticket.messages.isEmpty) Text(l10n.companyNoLocalReplies),
              for (final item in ticket.messages)
                ListTile(
                  dense: true,
                  title: Text(item.text),
                  subtitle: Text(
                    item.fromCompany
                        ? l10n.companyLabel
                        : l10n.companySupportDemo,
                  ),
                ),
              TextField(
                controller: message,
                decoration: InputDecoration(
                  labelText: l10n.companyAddLocalMessage,
                ),
              ),
              for (final item in ticket.attachments)
                Text(
                  '${l10n.companyAttachmentMetadata}: ${item.name} (${item.kind})',
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.companyClose),
          ),
          if (ticket.status != CompanyTicketStatus.closed)
            FilledButton(
              onPressed: () async {
                final next = ticket.status == CompanyTicketStatus.open
                    ? CompanyTicketStatus.inProgress
                    : ticket.status == CompanyTicketStatus.inProgress
                    ? CompanyTicketStatus.resolved
                    : CompanyTicketStatus.closed;
                await _repository.updateTicketStatus(ticket.id, next);
                if (context.mounted) Navigator.pop(context);
                if (mounted) _refresh();
              },
              child: Text(
                ticket.status == CompanyTicketStatus.open
                    ? l10n.companyStartReview
                    : l10n.companyAdvanceStatus,
              ),
            ),
          FilledButton(
            onPressed: () async {
              if (message.text.trim().isEmpty) return;
              await _repository.addTicketMessage(ticket.id, message.text);
              if (context.mounted) Navigator.pop(context);
              if (mounted) _refresh();
            },
            child: Text(l10n.companySaveMessage),
          ),
        ],
      ),
    );
    message.dispose();
  }
}
