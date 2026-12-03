import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:sabsudhrega_frontend/core/theme/workspace_widgets.dart';
import 'package:sabsudhrega_frontend/features/operations/data/document_pdf_service.dart';
import 'package:sabsudhrega_frontend/features/operations/data/operations_repository.dart';
import 'package:sabsudhrega_frontend/features/operations/domain/operations_models.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class OperationsHubScreen extends StatefulWidget {
  const OperationsHubScreen({
    super.key,
    required this.role,
    this.accountId = 'demo',
  });

  final String role;
  final String accountId;

  @override
  State<OperationsHubScreen> createState() => _OperationsHubScreenState();
}

class _OperationsHubScreenState extends State<OperationsHubScreen> {
  late final OperationsRepository _repository;
  late Future<DemoOperationSnapshot> _future;

  @override
  void initState() {
    super.initState();
    _repository = OperationsRepository(
      accountRole: widget.role,
      accountId: widget.accountId,
    );
    _future = Future<DemoOperationSnapshot>.value(_repository.snapshot);
  }

  void _reload(Future<DemoOperationSnapshot> future) {
    setState(() => _future = future);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Demo Operations'),
          backgroundColor: AppColors.background,
          elevation: 0,
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'AMC contracts'),
              Tab(text: 'Work orders'),
              Tab(text: 'Billing'),
              Tab(text: 'Email outbox'),
            ],
          ),
        ),
        body: FutureBuilder<DemoOperationSnapshot>(
          future: _future,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final data = snapshot.data!;
            return TabBarView(
              children: [
                _contracts(data),
                _workOrders(data),
                _billing(data),
                _emails(data),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _contracts(DemoOperationSnapshot data) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _DemoNotice(
          text: 'Fictional contracts only. Approval is not a legal signature or activation.',
        ),
        const SizedBox(height: 10),
        ...data.contracts
            .take(12)
            .map(
              (contract) => _OperationCard(
                icon: Icons.description_outlined,
                title: '${contract['contractNumber']}',
                subtitle:
                    '${contract['providerName']} -> ${contract['clientName']}\n${contract['type']} | ${contract['status']}',
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => OperationDocumentScreen.contract(
                          contract: contract,
                        ),
                      ),
                    ),
                    child: const Text('Preview PDF'),
                  ),
                  if (widget.role == 'company' && contract['status'] == 'draft')
                    FilledButton(
                      onPressed: () => _reload(
                        _repository.transitionContract(
                          contract['id'] as String,
                          ContractStatus.sentForApproval,
                          actor: 'Demo Company Admin',
                        ),
                      ),
                      child: const Text('Send approval'),
                    ),
                  if (widget.role == 'corporate' &&
                      contract['status'] == 'sentForApproval') ...[
                    FilledButton(
                      onPressed: () => _reload(
                        _repository.transitionContract(
                          contract['id'] as String,
                          ContractStatus.underReview,
                          actor: 'Demo Facilities Manager',
                        ),
                      ),
                      child: const Text('Review'),
                    ),
                    TextButton(
                      onPressed: () => _reload(
                        _repository.transitionContract(
                          contract['id'] as String,
                          ContractStatus.changesRequested,
                          actor: 'Demo Facilities Manager',
                          comment: 'Demo clarification requested',
                        ),
                      ),
                      child: const Text('Request changes'),
                    ),
                  ],
                  if (widget.role == 'corporate' &&
                      contract['status'] == 'underReview')
                    FilledButton(
                      onPressed: () => _reload(
                        _repository.transitionContract(
                          contract['id'] as String,
                          ContractStatus.accepted,
                          actor: 'Demo Finance Approver',
                        ),
                      ),
                      child: const Text('Accept contract'),
                    ),
                ],
              ),
            ),
      ],
    );
  }

  Widget _workOrders(DemoOperationSnapshot data) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _DemoNotice(
          text: 'Work reports require customer confirmation. Technician submission alone is not approval.',
        ),
        const SizedBox(height: 10),
        ...data.workOrders
            .take(12)
            .map(
              (order) => _OperationCard(
                icon: Icons.handyman_outlined,
                title: '${order['workOrderNumber']}',
                subtitle:
                    '${order['category']} | ${order['status']}\n${order['location']}',
                actions: [
                  if (widget.role == 'technician' &&
                      order['status'] == 'assigned')
                    FilledButton(
                      onPressed: () => _reload(
                        _repository.updateWorkOrder(
                          order['id'] as String,
                          WorkOrderStatus.accepted,
                          actor: 'Demo Technician',
                        ),
                      ),
                      child: const Text('Accept job'),
                    ),
                  if (data.workReports.any(
                    (report) => report['workOrderId'] == order['id'],
                  ))
                    TextButton(
                      onPressed: () {
                        final report = data.workReports.firstWhere(
                          (item) => item['workOrderId'] == order['id'],
                        );
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OperationDocumentScreen.workReport(
                              report: report,
                            ),
                          ),
                        );
                      },
                      child: const Text('Work report'),
                    ),
                ],
              ),
            ),
      ],
    );
  }

  Widget _billing(DemoOperationSnapshot data) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _DemoNotice(
          text: 'Invoices, receipts and GST values are fictional samples. No IRN or payment confirmation exists.',
        ),
        const SizedBox(height: 10),
        ...data.invoices
            .take(12)
            .map(
              (invoice) => _OperationCard(
                icon: Icons.receipt_long_outlined,
                title: '${invoice['invoiceNumber']}',
                subtitle:
                    '${invoice['description']}\nINR ${invoice['total']} | ${invoice['status']}',
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            OperationDocumentScreen.invoice(invoice: invoice),
                      ),
                    ),
                    child: const Text('Preview invoice'),
                  ),
                  if (widget.role == 'company' && invoice['status'] == 'paid')
                    TextButton(
                      onPressed: () {
                        final receipt = data.receipts.firstWhere(
                          (item) => item['invoiceId'] == invoice['id'],
                        );
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OperationDocumentScreen.receipt(
                              receipt: receipt,
                            ),
                          ),
                        );
                      },
                      child: const Text('Receipt'),
                    ),
                ],
              ),
            ),
      ],
    );
  }

  Widget _emails(DemoOperationSnapshot data) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _DemoNotice(
          text: 'Local outbox preview only. No email has been sent.',
        ),
        const SizedBox(height: 10),
        ...data.emailOutbox
            .take(20)
            .map(
              (email) => _OperationCard(
                icon: Icons.email_outlined,
                title: '${email['template']}',
                subtitle:
                    '${email['to']}\n${email['status']} | ${email['referenceId']}',
              ),
            ),
      ],
    );
  }
}

class OperationDocumentScreen extends StatelessWidget {
  const OperationDocumentScreen._({required this.title, required this.builder});

  final String title;
  final Future<Uint8List> Function(String localeCode) builder;

  factory OperationDocumentScreen.contract({
    required Map<String, dynamic> contract,
  }) => OperationDocumentScreen._(
    title: 'AMC contract preview',
    builder: (localeCode) =>
        DocumentPdfService.contract(contract, localeCode: localeCode),
  );

  factory OperationDocumentScreen.invoice({
    required Map<String, dynamic> invoice,
  }) => OperationDocumentScreen._(
    title: 'Invoice preview',
    builder: (localeCode) =>
        DocumentPdfService.invoice(invoice, localeCode: localeCode),
  );

  factory OperationDocumentScreen.workReport({
    required Map<String, dynamic> report,
  }) => OperationDocumentScreen._(
    title: 'Work report preview',
    builder: (localeCode) =>
        DocumentPdfService.workReport(report, localeCode: localeCode),
  );

  factory OperationDocumentScreen.receipt({
    required Map<String, dynamic> receipt,
  }) => OperationDocumentScreen._(
    title: 'Receipt preview',
    builder: (localeCode) =>
        DocumentPdfService.receipt(receipt, localeCode: localeCode),
  );

  factory OperationDocumentScreen.documentVersion({
    required Map<String, dynamic> document,
  }) => OperationDocumentScreen._(
    title: 'Document preview',
    builder: (localeCode) =>
        DocumentPdfService.documentVersion(document, localeCode: localeCode),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final localizedTitle = switch (title) {
      'Invoice preview' => l10n.invoicePreviewTitle,
      'Document preview' => l10n.documentsTitle,
      _ => title,
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(localizedTitle),
        actions: [
          IconButton(
            tooltip: l10n.sharePdfButton,
            onPressed: () async {
              final bytes = await builder(localeCode);
              await Printing.sharePdf(
                bytes: bytes,
                filename: 'sabsudhrega-demo-document.pdf',
              );
            },
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: PdfPreview(
        canChangeOrientation: false,
        canChangePageFormat: false,
        allowPrinting: true,
        allowSharing: true,
        build: (_) async => await builder(localeCode),
      ),
    );
  }
}

class _OperationCard extends StatelessWidget {
  const _OperationCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actions = const [],
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => WorkspacePanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: AppColors.brand),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(subtitle),
        ),
        if (actions.isNotEmpty) Wrap(spacing: 8, children: actions),
      ],
    ),
  );
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.accentSurface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    ),
    child: Text(
      text,
      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
    ),
  );
}
