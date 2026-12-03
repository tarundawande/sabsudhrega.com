import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:sabsudhrega_frontend/core/theme/workspace_widgets.dart';
import 'package:sabsudhrega_frontend/features/operations/data/operations_repository.dart';
import 'package:sabsudhrega_frontend/features/operations/presentation/operations_hub_screen.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

enum CorporateRecordType { reports, receipts, documents }

class CorporateWorkReportsScreen extends StatelessWidget {
  const CorporateWorkReportsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const CorporateRecordsScreen(type: CorporateRecordType.reports);
}

class CorporateReceiptsScreen extends StatelessWidget {
  const CorporateReceiptsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const CorporateRecordsScreen(type: CorporateRecordType.receipts);
}

class CorporateDocumentsScreen extends StatelessWidget {
  const CorporateDocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const CorporateRecordsScreen(type: CorporateRecordType.documents);
}

class CorporateRecordsScreen extends StatefulWidget {
  const CorporateRecordsScreen({super.key, required this.type});

  final CorporateRecordType type;

  @override
  State<CorporateRecordsScreen> createState() => _CorporateRecordsScreenState();
}

class _CorporateRecordsScreenState extends State<CorporateRecordsScreen> {
  late final OperationsRepository _repository;
  late Future<List<Map<String, dynamic>>> _future;
  String _query = '';
  String _status = '';

  @override
  void initState() {
    super.initState();
    _repository = OperationsRepository(accountRole: 'corporate');
    _future = _loadRecords();
  }

  Future<List<Map<String, dynamic>>> _loadRecords() async {
    final snapshot = await _repository.load();
    final records = switch (widget.type) {
      CorporateRecordType.reports => snapshot.workReports,
      CorporateRecordType.receipts => snapshot.receipts,
      CorporateRecordType.documents => snapshot.documentVersions,
    };
    return records.map(Map<String, dynamic>.from).toList(growable: false);
  }

  String _title(AppLocalizations l10n) => switch (widget.type) {
    CorporateRecordType.reports => l10n.workReportsTitle,
    CorporateRecordType.receipts => l10n.receiptsTitle,
    CorporateRecordType.documents => l10n.documentsTitle,
  };

  List<Map<String, dynamic>> _filtered(List<Map<String, dynamic>> records) {
    final query = _query.trim().toLowerCase();
    return records
        .where((record) {
          final matchesQuery =
              query.isEmpty ||
              record.values.any(
                (value) => '$value'.toLowerCase().contains(query),
              );
          final matchesStatus =
              _status.isEmpty ||
              '${record['customerConfirmation'] ?? record['status']}' ==
                  _status;
          return matchesQuery && matchesStatus;
        })
        .take(30)
        .toList(growable: false);
  }

  List<String> _statuses(List<Map<String, dynamic>> records) {
    final values =
        records
            .map(
              (record) =>
                  '${record['customerConfirmation'] ?? record['status'] ?? ''}',
            )
            .where((value) => value.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    return values;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          _title(l10n),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final records = snapshot.data!;
          final statuses = _statuses(records);
          final visible = _filtered(records);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: l10n.searchRecordsHint,
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              if (statuses.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: DropdownButtonFormField<String>(
                    initialValue: _status,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.filterStatusLabel,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text(l10n.allStatusesLabel),
                      ),
                      ...statuses.map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        ),
                      ),
                    ],
                    onChanged: (value) => setState(() => _status = value ?? ''),
                  ),
                ),
              Expanded(
                child: visible.isEmpty
                    ? Center(child: Text(l10n.noMatchingRecordsMessage))
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) => _CorporateRecordCard(
                          type: widget.type,
                          record: visible[index],
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CorporateRecordCard extends StatelessWidget {
  const _CorporateRecordCard({required this.type, required this.record});

  final CorporateRecordType type;
  final Map<String, dynamic> record;

  String _title() => switch (type) {
    CorporateRecordType.reports => '${record['workOrderNumber']}',
    CorporateRecordType.receipts => '${record['receiptNumber']}',
    CorporateRecordType.documents => '${record['fileName']}',
  };

  String _subtitle() => switch (type) {
    CorporateRecordType.reports =>
      '${record['problemDescription']}\n${record['customerConfirmation']}',
    CorporateRecordType.receipts =>
      '${record['invoiceId']} • INR ${record['amountInr']}\n${record['status']}',
    CorporateRecordType.documents =>
      '${record['documentId']} • v${record['version']}\n${record['createdAt']}',
  };

  IconData _icon() => switch (type) {
    CorporateRecordType.reports => Icons.assignment_turned_in_outlined,
    CorporateRecordType.receipts => Icons.check_circle_outline,
    CorporateRecordType.documents => Icons.folder_outlined,
  };

  @override
  Widget build(BuildContext context) => WorkspacePanel(
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(_icon(), color: AppColors.brand),
      title: Text(
        _title(),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(_subtitle()),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              CorporateRecordDetailScreen(type: type, record: record),
        ),
      ),
    ),
  );
}

class CorporateRecordDetailScreen extends StatelessWidget {
  const CorporateRecordDetailScreen({
    super.key,
    required this.type,
    required this.record,
  });

  final CorporateRecordType type;
  final Map<String, dynamic> record;

  String _title(AppLocalizations l10n) => switch (type) {
    CorporateRecordType.reports => '${record['workOrderNumber']}',
    CorporateRecordType.receipts => '${record['receiptNumber']}',
    CorporateRecordType.documents => '${record['fileName']}',
  };

  List<(String, String)> _fields(AppLocalizations l10n) => switch (type) {
    CorporateRecordType.reports => [
      (l10n.workOrderLabel, '${record['workOrderNumber']}'),
      (l10n.technicianLabel, '${record['technicianId']}'),
      (l10n.customerLabel, '${record['customerId']}'),
      (l10n.completionLabel, '${record['completedAt']}'),
      (l10n.problemLabel, '${record['problemDescription']}'),
      (l10n.workPerformedLabel, '${record['workPerformed']}'),
      (l10n.recordStatusLabel, '${record['customerConfirmation']}'),
    ],
    CorporateRecordType.receipts => [
      (l10n.paymentReceiptLabel, '${record['receiptNumber']}'),
      (l10n.invoiceLabel, '${record['invoiceId']}'),
      (l10n.amountLabel, 'INR ${record['amountInr']}'),
      (l10n.paidOnLabel, '${record['paidOn']}'),
      (l10n.methodLabel, '${record['method']}'),
      (l10n.recordStatusLabel, '${record['status']}'),
    ],
    CorporateRecordType.documents => [
      (l10n.documentVersionLabel, '${record['documentId']}'),
      (l10n.fileNameLabel, '${record['fileName']}'),
      (l10n.versionLabel, '${record['version']}'),
      (l10n.createdAtLabel, '${record['createdAt']}'),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(_title(l10n)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.accentSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(l10n.demoRecordNotice),
          ),
          const SizedBox(height: 12),
          WorkspacePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _fields(l10n)
                  .map(
                    (field) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            field.$1,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(field.$2),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          if (type == CorporateRecordType.reports ||
              type == CorporateRecordType.receipts ||
              type == CorporateRecordType.documents) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => switch (type) {
                    CorporateRecordType.reports =>
                      OperationDocumentScreen.workReport(report: record),
                    CorporateRecordType.receipts =>
                      OperationDocumentScreen.receipt(receipt: record),
                    CorporateRecordType.documents =>
                      OperationDocumentScreen.documentVersion(document: record),
                  },
                ),
              ),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: Text(l10n.previewPdfButton),
            ),
          ],
        ],
      ),
    );
  }
}
