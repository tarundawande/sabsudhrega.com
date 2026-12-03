import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:sabsudhrega_frontend/core/theme/workspace_widgets.dart';
import 'package:sabsudhrega_frontend/features/operations/data/operations_repository.dart';
import 'package:sabsudhrega_frontend/features/operations/domain/operations_models.dart';
import 'package:sabsudhrega_frontend/features/operations/presentation/operations_hub_screen.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class GstSettingsScreen extends StatefulWidget {
  const GstSettingsScreen({super.key});

  @override
  State<GstSettingsScreen> createState() => _GstSettingsScreenState();
}

class _GstSettingsScreenState extends State<GstSettingsScreen> {
  final _legalName = TextEditingController(
    text: 'Demo Sabsudhrega Services Pvt Ltd',
  );
  final _gstin = TextEditingController(text: 'DEMO-GST-NOT-VERIFIED');
  bool registered = true;
  String stateCode = '27';

  @override
  void initState() {
    super.initState();
    _loadSavedSettings();
  }

  Future<void> _loadSavedSettings() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _legalName.text =
          preferences.getString('demo_gst_legal_name') ?? _legalName.text;
      _gstin.text = preferences.getString('demo_gst_gstin') ?? _gstin.text;
      registered = preferences.getBool('demo_gst_registered') ?? registered;
      stateCode = preferences.getString('demo_gst_state_code') ?? stateCode;
    });
  }

  @override
  void dispose() {
    _legalName.dispose();
    _gstin.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('demo_gst_legal_name', _legalName.text.trim());
    await preferences.setString('demo_gst_gstin', _gstin.text.trim());
    await preferences.setBool('demo_gst_registered', registered);
    await preferences.setString('demo_gst_state_code', stateCode);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.gstSettingsSavedMessage),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _ModuleScaffold(
      title: l10n.gstSettingsTitle,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _DemoModuleNotice(text: l10n.gstDemoNotice),
          const SizedBox(height: 12),
          TextField(
            controller: _legalName,
            decoration: InputDecoration(labelText: l10n.businessLegalNameLabel),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.gstRegisteredLabel),
            value: registered,
            onChanged: (value) => setState(() => registered = value),
          ),
          TextField(
            controller: _gstin,
            decoration: InputDecoration(
              labelText: l10n.gstinDemoIdentifierLabel,
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: stateCode,
            decoration: InputDecoration(labelText: l10n.supplierStateCodeLabel),
            items: [
              DropdownMenuItem(
                value: '27',
                child: Text(l10n.maharashtraStateOption),
              ),
              DropdownMenuItem(
                value: '29',
                child: Text(l10n.karnatakaStateOption),
              ),
            ],
            onChanged: (value) =>
                setState(() => stateCode = value ?? stateCode),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _save,
            child: Text(l10n.saveGstSettingsButton),
          ),
        ],
      ),
    );
  }
}

class InvoicesScreen extends StatelessWidget {
  const InvoicesScreen({super.key, this.role = 'company'});
  final String role;
  @override
  Widget build(BuildContext context) => _RecordsScreen(
    title: AppLocalizations.of(context)!.invoicesTitle,
    role: role,
    type: _RecordType.invoices,
  );
}

class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key, this.role = 'company'});
  final String role;
  @override
  Widget build(BuildContext context) => _RecordsScreen(
    title: AppLocalizations.of(context)!.paymentsTitle,
    role: role,
    type: _RecordType.payments,
  );
}

class ReceiptsScreen extends StatelessWidget {
  const ReceiptsScreen({super.key, this.role = 'company'});
  final String role;
  @override
  Widget build(BuildContext context) => _RecordsScreen(
    title: AppLocalizations.of(context)!.receiptsTitle,
    role: role,
    type: _RecordType.receipts,
  );
}

class AmcContractsScreen extends StatelessWidget {
  const AmcContractsScreen({super.key, this.role = 'company'});
  final String role;
  @override
  Widget build(BuildContext context) => _RecordsScreen(
    title: AppLocalizations.of(context)!.amcContractsTitle,
    role: role,
    type: _RecordType.contracts,
  );
}

class WorkReportsScreen extends StatelessWidget {
  const WorkReportsScreen({super.key, this.role = 'customer'});
  final String role;
  @override
  Widget build(BuildContext context) => _RecordsScreen(
    title: AppLocalizations.of(context)!.workReportsTitle,
    role: role,
    type: _RecordType.reports,
  );
}

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key, this.role = 'company'});
  final String role;
  @override
  Widget build(BuildContext context) => _RecordsScreen(
    title: AppLocalizations.of(context)!.documentsTitle,
    role: role,
    type: _RecordType.documents,
  );
}

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});
  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class EmployeeManagementScreen extends StatelessWidget {
  const EmployeeManagementScreen({super.key});
  @override
  Widget build(BuildContext context) => const _SimpleSettingsScreen(
    title: 'Employee Management',
    entries: [
      'Demo Facilities Manager',
      'Demo Finance Approver',
      'Demo Service Coordinator',
    ],
  );
}

class RolesPermissionsScreen extends StatelessWidget {
  const RolesPermissionsScreen({super.key});
  @override
  Widget build(BuildContext context) => const _SimpleSettingsScreen(
    title: 'Roles & Permissions',
    entries: [
      'Facilities Manager: contract approval',
      'Finance Approver: billing review',
      'Technician: work report submission',
    ],
  );
}

class NotificationPreferencesScreen extends StatelessWidget {
  const NotificationPreferencesScreen({super.key});
  @override
  Widget build(BuildContext context) => const _SimpleSettingsScreen(
    title: 'Notification Preferences',
    entries: [
      'Contract approvals: enabled',
      'Invoice reminders: enabled',
      'Service updates: enabled',
    ],
  );
}

class SecuritySettingsScreen extends StatelessWidget {
  const SecuritySettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => const _SimpleSettingsScreen(
    title: 'Security Settings',
    entries: [
      'Demo session security',
      'Local profile protection',
      'Backend authentication required for production',
    ],
  );
}

class BankDetailsScreen extends StatelessWidget {
  const BankDetailsScreen({super.key});
  @override
  Widget build(BuildContext context) => const _SimpleSettingsScreen(
    title: 'Bank Details',
    entries: [
      'Demo account ending 4821',
      'Payout schedule: monthly',
      'No real payment account is connected',
    ],
  );
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  bool notifications = true;
  bool compactMode = false;
  @override
  Widget build(BuildContext context) => _ModuleScaffold(
    title: 'Account Settings',
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        WorkspacePanel(
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Local notifications'),
                value: notifications,
                onChanged: (value) => setState(() => notifications = value),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Compact cards'),
                value: compactMode,
                onChanged: (value) => setState(() => compactMode = value),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const _DemoModuleNotice(
          text: 'Security, authentication and notification delivery require backend integration.',
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Account settings saved locally')),
          ),
          child: const Text('Save settings'),
        ),
      ],
    ),
  );
}

enum _RecordType { invoices, payments, receipts, contracts, reports, documents }

class _RecordsScreen extends StatefulWidget {
  const _RecordsScreen({
    required this.title,
    required this.role,
    required this.type,
  });
  final String title;
  final String role;
  final _RecordType type;
  @override
  State<_RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<_RecordsScreen> {
  late final OperationsRepository repository = OperationsRepository(
    accountRole: widget.role,
  );
  late Future<DemoOperationSnapshot> future =
      Future<DemoOperationSnapshot>.value(repository.snapshot);
  String query = '';

  List<Map<String, dynamic>> records(DemoOperationSnapshot data) {
    final result = switch (widget.type) {
      _RecordType.invoices || _RecordType.payments => data.invoices,
      _RecordType.receipts => data.receipts,
      _RecordType.contracts => data.contracts,
      _RecordType.reports => data.workReports,
      _RecordType.documents => data.documentVersions,
    };
    return result
        .where(
          (row) => row.values.any(
            (value) => '$value'.toLowerCase().contains(query.toLowerCase()),
          ),
        )
        .take(30)
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) => _ModuleScaffold(
    title: widget.title,
    child: FutureBuilder<DemoOperationSnapshot>(
      future: future,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final rows = records(snapshot.data!);
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: AppLocalizations.of(context)!.searchRecordsHint,
                ),
                onChanged: (value) => setState(() => query = value),
              ),
            ),
            Expanded(
              child: rows.isEmpty
                  ? Center(
                      child: Text(
                        AppLocalizations.of(context)!.noMatchingRecordsMessage,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: rows.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) =>
                          _RecordCard(type: widget.type, row: rows[index]),
                    ),
            ),
          ],
        );
      },
    ),
  );
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.type, required this.row});
  final _RecordType type;
  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) {
    final title =
        row['invoiceNumber'] ??
        row['receiptNumber'] ??
        row['contractNumber'] ??
        row['workOrderNumber'] ??
        row['fileName'] ??
        row['id'];
    final l10n = AppLocalizations.of(context)!;
    final subtitle = switch (type) {
      _RecordType.invoices =>
        '${row['description']}\nINR ${row['total']} | ${row['status']}',
      _RecordType.payments =>
        '${l10n.paymentDetailsTitle}: ${row['status']}\n${l10n.invoiceLabel}: ${row['id']}',
      _RecordType.receipts =>
        '${l10n.invoiceLabel}: ${row['invoiceId']}\nINR ${row['amountInr']} | ${row['status']}',
      _RecordType.contracts =>
        '${row['providerName']} -> ${row['clientName']}\n${row['type']} | ${row['status']}',
      _RecordType.reports =>
        '${l10n.workOrderLabel}: ${row['workOrderNumber']}\n${l10n.recordStatusLabel}: ${row['customerConfirmation']}',
      _RecordType.documents =>
        '${l10n.documentsTitle}: ${row['documentId']}\n${l10n.versionLabel} ${row['version']} | ${row['createdAt']}',
    };
    return WorkspacePanel(
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(_icon(type), color: AppColors.brand),
        title: Text(
          '$title',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(subtitle),
        trailing: type == _RecordType.invoices
            ? IconButton(
                tooltip: l10n.previewPdfButton,
                icon: const Icon(Icons.picture_as_pdf_outlined),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        OperationDocumentScreen.invoice(invoice: row),
                  ),
                ),
              )
            : const Icon(Icons.chevron_right),
        onTap: () => _openDetail(context),
      ),
    );
  }

  void _openDetail(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OperationsRecordDetailScreen(
          title: titleText,
          row: row,
          type: type,
        ),
      ),
    );
  }

  String get titleText =>
      '${row['invoiceNumber'] ?? row['receiptNumber'] ?? row['contractNumber'] ?? row['workOrderNumber'] ?? row['fileName'] ?? row['id']}';

  static IconData _icon(_RecordType type) => switch (type) {
    _RecordType.invoices => Icons.receipt_long_outlined,
    _RecordType.payments => Icons.payments_outlined,
    _RecordType.receipts => Icons.check_circle_outline,
    _RecordType.contracts => Icons.description_outlined,
    _RecordType.reports => Icons.assignment_turned_in_outlined,
    _RecordType.documents => Icons.folder_outlined,
  };
}

class OperationsRecordDetailScreen extends StatelessWidget {
  const OperationsRecordDetailScreen({
    super.key,
    required this.title,
    required this.row,
    required this.type,
  });
  final String title;
  final Map<String, dynamic> row;
  final Object type;

  List<(String, String)> _fields(AppLocalizations l10n) {
    if (type == _RecordType.invoices || type == _RecordType.payments) {
      return [
        (l10n.invoiceNumberLabel, '${row['invoiceNumber']}'),
        (l10n.supplierLabel, '${row['supplierName']}'),
        (l10n.recipientLabel, '${row['recipientName']}'),
        (l10n.invoiceDateLabel, '${row['date']}'),
        (l10n.placeOfSupplyLabel, '${row['placeOfSupply']}'),
        (l10n.descriptionLabel, '${row['description']}'),
        (l10n.taxableValueLabel, 'INR ${row['taxableValue']}'),
        (l10n.cgstLabel, 'INR ${row['cgst']}'),
        (l10n.sgstLabel, 'INR ${row['sgst']}'),
        (l10n.igstLabel, 'INR ${row['igst']}'),
        (l10n.totalLabel, 'INR ${row['total']}'),
        (l10n.recordStatusLabel, '${row['status']}'),
      ];
    }
    if (type == _RecordType.contracts) {
      return [
        (l10n.contractNumberLabel, '${row['contractNumber']}'),
        (l10n.providerLabel, '${row['providerName']}'),
        (l10n.clientLabel, '${row['clientName']}'),
        (l10n.effectivePeriodLabel, '${row['startDate']} - ${row['endDate']}'),
        (l10n.recordStatusLabel, '${row['status']}'),
      ];
    }
    return row.entries
        .map((entry) => (entry.key, '${entry.value}'))
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) => _ModuleScaffold(
    title: title,
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _DemoModuleNotice(text: AppLocalizations.of(context)!.demoRecordNotice),
        const SizedBox(height: 12),
        WorkspacePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _fields(AppLocalizations.of(context)!)
                .map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.$1,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        Text(entry.$2),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Demo record changes are saved by the owning workflow',
              ),
            ),
          ),
          child: Text(AppLocalizations.of(context)!.confirmButton),
        ),
      ],
    ),
  );
}

class _ModuleScaffold extends StatelessWidget {
  const _ModuleScaffold({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(
      title: Text(title),
      backgroundColor: AppColors.background,
      elevation: 0,
    ),
    body: child,
  );
}

class _SimpleSettingsScreen extends StatelessWidget {
  const _SimpleSettingsScreen({required this.title, required this.entries});
  final String title;
  final List<String> entries;
  @override
  Widget build(BuildContext context) => _ModuleScaffold(
    title: title,
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...entries.map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: WorkspacePanel(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.check_circle_outline,
                  color: AppColors.success,
                ),
                title: Text(entry),
                trailing: TextButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Demo setting saved locally')),
                  ),
                  child: const Text('Edit'),
                ),
              ),
            ),
          ),
        ),
        const _DemoModuleNotice(
          text: 'This is fictional local demo configuration. Production authorization and account verification require backend integration.',
        ),
      ],
    ),
  );
}

class _DemoModuleNotice extends StatelessWidget {
  const _DemoModuleNotice({required this.text});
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
