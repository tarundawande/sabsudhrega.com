import 'package:sabsudhrega_frontend/core/theme/workspace_widgets.dart';
import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:sabsudhrega_frontend/core/theme/app_spacing.dart';
import 'package:sabsudhrega_frontend/core/widgets/demo_ui_widgets.dart';
import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/features/corporate/data/corporate_repository.dart';
import 'package:sabsudhrega_frontend/features/corporate/data/corporate_amc_enquiry_repository.dart';
import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_models.dart';
import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_amc_enquiry.dart';
import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_service_request.dart';
import 'package:sabsudhrega_frontend/features/corporate/data/corporate_service_request_repository.dart';
import 'package:sabsudhrega_frontend/features/corporate/presentation/screens/corporate_service_request_screens.dart';
import 'package:sabsudhrega_frontend/features/operations/presentation/operations_hub_screen.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

export 'package:sabsudhrega_frontend/features/corporate/presentation/screens/corporate_service_request_screens.dart';

class CorporateContractsScreen extends StatelessWidget {
  const CorporateContractsScreen({
    super.key,
    this.organizationId = 'demo_corporate',
  });

  final String organizationId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          l10n.amcContractsTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<List<AmcContract>>(
        future: DemoCorporateRepository(organizationId: organizationId)
            .loadContracts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final contracts = snapshot.data ?? const <AmcContract>[];
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: contracts.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final c = contracts[index];
              return ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.border),
                ),
                title: Text(
                  c.provider,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  '${c.id} • ${c.type}\n${c.startDate} - ${c.endDate}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                isThreeLine: true,
                trailing: const Icon(
                  Icons.chevron_right,
                  color: AppColors.textSecondary,
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          CorporateContractDetailScreen(contract: c),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class CorporateContractDetailScreen extends StatelessWidget {
  const CorporateContractDetailScreen({super.key, required this.contract});

  final AmcContract contract;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          l10n.contractDetailsTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              contract.provider,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${contract.id} • ${contract.type}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              '${contract.startDate} - ${contract.endDate}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              contract.status,
              style: const TextStyle(
                color: AppColors.brand,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${l10n.amcCoveredServicesLabel}: ${contract.coveredServices.join(', ')}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class CorporateEquipmentScreen extends StatelessWidget {
  const CorporateEquipmentScreen({
    super.key,
    this.organizationId = 'demo_corporate',
  });

  final String organizationId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          l10n.equipmentTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<List<CorporateEquipment>>(
        future: DemoCorporateRepository(organizationId: organizationId)
            .loadEquipment(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final equipment = snapshot.data ?? const <CorporateEquipment>[];
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: equipment.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final e = equipment[index];
              return ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.border),
                ),
                title: Text(
                  e.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  '${e.brand} ${e.model} • ${e.assetId}\n${e.location} • ${e.coverage}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                isThreeLine: true,
              );
            },
          );
        },
      ),
    );
  }
}

class CorporateTicketsScreen extends StatefulWidget {
  const CorporateTicketsScreen({
    super.key,
    this.organizationId = 'demo_corporate',
  });

  final String organizationId;

  @override
  State<CorporateTicketsScreen> createState() => _CorporateTicketsScreenState();
}

class _CorporateTicketsScreenState extends State<CorporateTicketsScreen> {
  late final DemoCorporateRepository _repository;
  late Future<List<CorporateTicket>> _future;

  @override
  void initState() {
    super.initState();
    _repository = DemoCorporateRepository(
      organizationId: widget.organizationId,
    );
    _future = _repository.loadTickets();
  }

  Future<void> _createTicket() async {
    final title = TextEditingController();
    final description = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create service ticket'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(labelText: 'Issue title'),
            ),
            TextField(
              controller: description,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (title.text.trim().isEmpty ||
                  description.text.trim().isEmpty) {
                return;
              }
              await _repository.saveTicket(
                CorporateTicket(
                  id: 'TKT-${DateTime.now().millisecondsSinceEpoch % 100000}',
                  title: title.text.trim(),
                  equipment: 'To be assigned',
                  provider: 'Provider selection pending',
                  createdDate: '23 Nov 2026',
                  status: 'Open',
                  description: description.text.trim(),
                ),
              );
              if (context.mounted) Navigator.pop(context, true);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
    title.dispose();
    description.dispose();
    if (saved == true && mounted) {
      setState(() => _future = _repository.loadTickets());
    }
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
          l10n.serviceRequestsTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(onPressed: _createTicket, icon: const Icon(Icons.add)),
        ],
      ),
      body: FutureBuilder<List<CorporateTicket>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final tickets = snapshot.data ?? const <CorporateTicket>[];
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: tickets.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final t = tickets[index];
              return ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.border),
                ),
                title: Text(
                  t.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  '${t.id} • ${t.equipment}\n${t.provider} • ${t.createdDate}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                trailing: Text(
                  t.status,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brand,
                  ),
                ),
                isThreeLine: true,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CorporateTicketDetailScreen(ticket: t),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class CorporateTicketDetailScreen extends StatelessWidget {
  const CorporateTicketDetailScreen({
    super.key,
    required this.ticket,
    this.organizationId = 'demo_corporate',
  });

  final CorporateTicket ticket;
  final String organizationId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          l10n.ticketDetailsTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ticket.title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${ticket.id} • ${ticket.equipment}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            Text(
              '${ticket.provider} • ${ticket.createdDate}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              ticket.description,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              ticket.status,
              style: const TextStyle(
                color: AppColors.brand,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CorporateServiceHistoryScreen extends StatefulWidget {
  const CorporateServiceHistoryScreen({
    super.key,
    this.organizationId = 'demo_corporate',
  });

  final String organizationId;

  @override
  State<CorporateServiceHistoryScreen> createState() =>
      _CorporateServiceHistoryScreenState();
}

class _CorporateServiceHistoryScreenState
    extends State<CorporateServiceHistoryScreen> {
  CorporateServiceRequestStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          l10n.serviceHistoryTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<List<CorporateServiceRequest>>(
        future: CorporateServiceRequestRepository(
          organizationId: widget.organizationId,
        ).loadRequests(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final requests = snapshot.data!
              .where(
                (request) =>
                    _statusFilter == null || request.status == _statusFilter,
              )
              .toList();
          final allRequests = snapshot.data!;
          final filter = Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _statusFilter == null,
                onSelected: (_) => setState(() => _statusFilter = null),
              ),
              for (final status in CorporateServiceRequestStatus.values)
                ChoiceChip(
                  label: Text(status.name),
                  selected: _statusFilter == status,
                  onSelected: (_) => setState(() => _statusFilter = status),
                ),
            ],
          );
          if (allRequests.isEmpty) {
            return _emptyHistory(context, l10n);
          }
          if (requests.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  filter,
                  const SizedBox(height: 12),
                  const Text('No requests match this filter.'),
                ],
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              filter,
              const SizedBox(height: 12),
              for (final request in requests)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: WorkspacePanel(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.history,
                        color: AppColors.brand,
                      ),
                      title: Text(request.service),
                      subtitle: Text(
                        '${request.providerName} • ${request.branch}\n'
                        '${request.preferredDate} ${request.preferredTime} • '
                        '${request.status.name}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showRequestDetail(context, request),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _emptyHistory(BuildContext context, AppLocalizations l10n) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.history, size: 48, color: AppColors.textSecondary),
          const SizedBox(height: 12),
          Text(
            l10n.emptyNoRequestsTitle,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.emptyNoRequestsHint,
            style: const TextStyle(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );

  void _showRequestDetail(
    BuildContext context,
    CorporateServiceRequest request,
  ) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(request.service),
        content: Text(
          '${request.id}\n${request.providerName}\n${request.branch}\n'
          '${request.preferredDate} ${request.preferredTime}\n'
          'Status: ${request.status.name}\n\n${request.requirements}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class CorporateBillingScreen extends StatelessWidget {
  const CorporateBillingScreen({
    super.key,
    this.organizationId = 'demo_corporate',
  });

  final String organizationId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          l10n.billingTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<List<CorporateInvoice>>(
        future: DemoCorporateRepository(organizationId: organizationId)
            .loadInvoices(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final invoices = snapshot.data ?? const <CorporateInvoice>[];
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: invoices.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final inv = invoices[index];
              return ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.border),
                ),
                title: Text(
                  inv.id,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  '${inv.provider} • ${inv.date}\n${inv.amount} • ${inv.status}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                trailing: IconButton(
                  tooltip: l10n.previewPdfButton,
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => OperationDocumentScreen.invoice(
                        invoice: _corporateInvoicePdfData(inv),
                      ),
                    ),
                  ),
                ),
                isThreeLine: true,
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text(inv.id),
                    content: Text(
                      '${inv.provider}\n${inv.date}\n${inv.amount} • ${inv.status}'
                      '${inv.related == null ? '' : '\n${l10n.relatedInvoiceLabel}: ${inv.related}'}\n\n'
                      '${l10n.demoBillingNotice}',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(l10n.closeButton),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

Map<String, dynamic> _corporateInvoicePdfData(CorporateInvoice invoice) => {
  'invoiceNumber': invoice.id,
  'date': invoice.date,
  'referenceId': invoice.related ?? 'AMC-DEMO-001',
  'placeOfSupply': 'Maharashtra',
  'stateCode': '27',
  'status': invoice.status,
  'supplierName': invoice.provider,
  'supplierAddress': 'Demo Supplier Estate, Pune',
  'supplierGstin': 'DEMO-GST-NOT-VERIFIED',
  'recipientName': 'Demo Manufacturing Ltd.',
  'recipientAddress': 'Plant 1, Pune',
  'recipientGstin': 'DEMO-RECIPIENT-NOT-VERIFIED',
  'description': 'AMC maintenance service',
  'sac': '9987',
  'quantity': '1',
  'taxableValue': invoice.amount.replaceAll(RegExp(r'[^0-9.]'), ''),
  'discount': '0',
  'cgst': '0',
  'sgst': '0',
  'igst': '0',
  'total': invoice.amount.replaceAll(RegExp(r'[^0-9.]'), ''),
  'paymentTerms': 'Demo payment terms only',
  'demoNote': 'SAMPLE / DEMO invoice. No government IRN or payment was issued.',
};

class CorporateProvidersScreen extends StatefulWidget {
  const CorporateProvidersScreen({
    super.key,
    this.organizationId = 'demo_corporate',
  });

  final String organizationId;

  @override
  State<CorporateProvidersScreen> createState() =>
      _CorporateProvidersScreenState();
}

class _CorporateProvidersScreenState extends State<CorporateProvidersScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final Future<List<CorporateProvider>> _providersFuture;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _providersFuture = DemoCorporateRepository(
      organizationId: widget.organizationId,
    ).loadProviders();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
          l10n.maintenanceProvidersTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<List<CorporateProvider>>(
        future: _providersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final providers = (snapshot.data ?? const <CorporateProvider>[])
              .where(
                (provider) =>
                    _query.isEmpty ||
                    provider.name.toLowerCase().contains(_query) ||
                    provider.contractSummary.toLowerCase().contains(_query) ||
                    provider.location.toLowerCase().contains(_query) ||
                    provider.availability.toLowerCase().contains(_query) ||
                    provider.services.any(
                      (service) => service.toLowerCase().contains(_query),
                    ),
              )
              .toList();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              AppSearchField(
                controller: _searchController,
                hintText: l10n.providerSearchHint,
                onChanged: (value) =>
                    setState(() => _query = value.trim().toLowerCase()),
              ),
              const SizedBox(height: AppSpacing.md),
              if (providers.isEmpty)
                Center(child: Text(l10n.noProvidersFoundMessage))
              else
                ...providers.map(
                  (provider) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ListTile(
                      tileColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.accentSurface,
                        child: Icon(Icons.business, color: AppColors.brand),
                      ),
                      title: Text(
                        provider.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        '${provider.location} • ${provider.availability}\n${provider.contractSummary}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      trailing: provider.verified
                          ? const Icon(Icons.verified, color: Colors.blue)
                          : null,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CorporateProviderDetailScreen(
                            provider: provider,
                            organizationId: widget.organizationId,
                          ),
                        ),
                      ),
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

class CorporateProviderDetailScreen extends StatelessWidget {
  const CorporateProviderDetailScreen({
    super.key,
    required this.provider,
    this.organizationId = 'demo_corporate',
  });

  final CorporateProvider provider;
  final String organizationId;

  void _showExternalContactUnavailable(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('External contact unavailable in demo'),
        content: const Text(
          'Call, WhatsApp and email are not connected in this local demo. '
          'Use a scoped in-app enquiry instead.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CorporateOneTimeServiceScreen(
                    provider: provider,
                    organizationId: organizationId,
                  ),
                ),
              );
            },
            child: const Text('Open scoped enquiry'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(provider.name)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const DemoModeBanner(),
          const SizedBox(height: AppSpacing.lg),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: AppColors.accentSurface,
              child: Icon(Icons.business, color: AppColors.brand),
            ),
            title: Text(provider.name),
            subtitle: Text(
              provider.verified ? l10n.providerVerified : l10n.providerPending,
            ),
            trailing: provider.verified
                ? const Icon(Icons.verified, color: Colors.blue)
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          AppFormSection(
            title: l10n.providerCoverageTitle,
            child: Text(
              '${provider.location}\n${provider.availability}\n${provider.services.join(', ')}',
            ),
          ),
          AppPrimaryButton(
            label: l10n.requestAmcQuoteButton,
            icon: Icons.request_quote_outlined,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CorporateAmcEnquiryScreen(
                  provider: provider,
                  organizationId: organizationId,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppSecondaryButton(
            label: l10n.oneTimeServiceTitle,
            icon: Icons.build_outlined,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CorporateOneTimeServiceScreen(
                  provider: provider,
                  organizationId: organizationId,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.demoContactOptionsTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.call_outlined),
                label: Text(l10n.callButton),
                onPressed: () => _showExternalContactUnavailable(context),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.chat_outlined),
                label: Text(l10n.whatsappButton),
                onPressed: () => _showExternalContactUnavailable(context),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.email_outlined),
                label: Text(l10n.emailButton),
                onPressed: () => _showExternalContactUnavailable(context),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.question_answer_outlined),
                label: Text(l10n.inAppEnquiryButton),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CorporateOneTimeServiceScreen(
                      provider: provider,
                      organizationId: organizationId,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CorporateAmcEnquiryScreen extends StatefulWidget {
  const CorporateAmcEnquiryScreen({
    super.key,
    required this.provider,
    this.organizationId = 'demo_corporate',
  });

  final CorporateProvider provider;
  final String organizationId;

  @override
  State<CorporateAmcEnquiryScreen> createState() =>
      _CorporateAmcEnquiryScreenState();
}

class _CorporateAmcEnquiryScreenState extends State<CorporateAmcEnquiryScreen> {
  final _formKey = GlobalKey<FormState>();
  late final CorporateAmcEnquiryRepository _repository;
  late final TextEditingController _equipmentController;
  late final TextEditingController _notesController;
  String _branch = 'Plant 1';
  String _frequency = 'Quarterly';
  int _step = 0;
  CorporateAmcEnquiry? _submitted;

  @override
  void initState() {
    super.initState();
    _repository = CorporateAmcEnquiryRepository(
      organizationId: widget.organizationId,
    );
    _equipmentController = TextEditingController();
    _notesController = TextEditingController();
    _restoreDraft();
  }

  Future<void> _restoreDraft() async {
    final draft = await _repository.loadDraft(widget.provider.id);
    if (!mounted || draft == null) return;
    _equipmentController.text = draft.equipment;
    _notesController.text = draft.notes;
    setState(() {
      _branch = draft.branch;
      _frequency = draft.frequency;
    });
  }

  @override
  void dispose() {
    _equipmentController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  CorporateAmcEnquiry _current({
    CorporateAmcEnquiryStatus status = CorporateAmcEnquiryStatus.draft,
  }) {
    final now = DateTime.now();
    return CorporateAmcEnquiry(
      id: 'AMC-${now.millisecondsSinceEpoch}',
      providerId: widget.provider.id,
      providerName: widget.provider.name,
      equipment: _equipmentController.text.trim(),
      branch: _branch,
      frequency: _frequency,
      notes: _notesController.text.trim(),
      status: status,
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<void> _saveDraft() async {
    await _repository.saveDraft(_current());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.amcDraftSavedMessage),
      ),
    );
  }

  void _review() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _step = 1);
  }

  Future<void> _submit() async {
    final enquiry = await _repository.submit(_current());
    if (!mounted) return;
    setState(() => _submitted = enquiry);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.amcEnquiryTitle)),
      body: _submitted != null
          ? _AmcConfirmation(enquiry: _submitted!)
          : _step == 1
          ? _AmcReview(
              enquiry: _current(),
              onBack: () => setState(() => _step = 0),
              onSubmit: _submit,
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  const DemoModeBanner(),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    widget.provider.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    key: const Key('amc-equipment-field'),
                    controller: _equipmentController,
                    decoration: InputDecoration(labelText: l10n.equipmentLabel),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? l10n.amcEquipmentRequired
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    key: const Key('amc-branch-field'),
                    initialValue: _branch,
                    decoration: InputDecoration(labelText: l10n.amcBranchLabel),
                    items: ['Plant 1', 'Plant 2', 'Head Office']
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _branch = value!),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    key: const Key('amc-frequency-field'),
                    initialValue: _frequency,
                    decoration: InputDecoration(
                      labelText: l10n.amcFrequencyLabel,
                    ),
                    items: ['Monthly', 'Quarterly', 'Half-yearly', 'Yearly']
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _frequency = value!),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    key: const Key('amc-notes-field'),
                    controller: _notesController,
                    maxLines: 4,
                    decoration: InputDecoration(labelText: l10n.amcNotesLabel),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppPrimaryButton(
                    label: l10n.reviewAmcButton,
                    icon: Icons.preview_outlined,
                    onPressed: _review,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppSecondaryButton(
                    label: l10n.saveAmcDraftButton,
                    onPressed: _saveDraft,
                  ),
                ],
              ),
            ),
    );
  }
}

class _AmcReview extends StatelessWidget {
  const _AmcReview({
    required this.enquiry,
    required this.onBack,
    required this.onSubmit,
  });
  final CorporateAmcEnquiry enquiry;
  final VoidCallback onBack;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        const DemoModeBanner(),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.reviewAmcTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.md),
        _ReviewRow(label: l10n.providerLabel, value: enquiry.providerName),
        _ReviewRow(label: l10n.equipmentLabel, value: enquiry.equipment),
        _ReviewRow(label: l10n.amcBranchLabel, value: enquiry.branch),
        _ReviewRow(label: l10n.amcFrequencyLabel, value: enquiry.frequency),
        _ReviewRow(
          label: l10n.amcNotesLabel,
          value: enquiry.notes.isEmpty ? l10n.notProvidedLabel : enquiry.notes,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppPrimaryButton(
          label: l10n.submitAmcEnquiryButton,
          icon: Icons.send_outlined,
          onPressed: onSubmit,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSecondaryButton(label: l10n.editAmcButton, onPressed: onBack),
      ],
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class _AmcConfirmation extends StatelessWidget {
  const _AmcConfirmation({required this.enquiry});
  final CorporateAmcEnquiry enquiry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: AppColors.success, size: 56),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.amcEnquirySubmittedMessage, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text('${l10n.enquiryIdLabel}: ${enquiry.id}'),
            const SizedBox(height: AppSpacing.lg),
            AppPrimaryButton(
              label: l10n.doneButton,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }
}

class CorporateMyAmcEnquiriesScreen extends StatefulWidget {
  const CorporateMyAmcEnquiriesScreen({
    super.key,
    this.organizationId = 'demo_corporate',
  });

  final String organizationId;

  @override
  State<CorporateMyAmcEnquiriesScreen> createState() =>
      _CorporateMyAmcEnquiriesScreenState();
}

class _CorporateMyAmcEnquiriesScreenState
    extends State<CorporateMyAmcEnquiriesScreen> {
  late final CorporateAmcEnquiryRepository _repository;
  late Future<List<CorporateAmcEnquiry>> _future;

  @override
  void initState() {
    super.initState();
    _repository = CorporateAmcEnquiryRepository(
      organizationId: widget.organizationId,
    );
    _future = _repository.loadEnquiries();
  }

  void _reload() => setState(() => _future = _repository.loadEnquiries());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.myAmcEnquiriesTitle)),
      body: FutureBuilder<List<CorporateAmcEnquiry>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final enquiries = snapshot.data ?? const <CorporateAmcEnquiry>[];
          if (enquiries.isEmpty) {
            return Center(child: Text(l10n.noAmcEnquiriesMessage));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: enquiries.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final enquiry = enquiries[index];
              return ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.border),
                ),
                title: Text(enquiry.providerName),
                subtitle: Text('${enquiry.equipment} • ${enquiry.branch}'),
                trailing: AppStatusChip(
                  label: _statusLabel(l10n, enquiry.status),
                  tone: enquiry.status == CorporateAmcEnquiryStatus.quoted
                      ? AppStatusTone.success
                      : AppStatusTone.info,
                ),
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CorporateAmcEnquiryDetailScreen(
                        enquiry: enquiry,
                        organizationId: widget.organizationId,
                      ),
                    ),
                  );
                  if (mounted) _reload();
                },
              );
            },
          );
        },
      ),
    );
  }
}

class CorporateAmcEnquiryDetailScreen extends StatefulWidget {
  const CorporateAmcEnquiryDetailScreen({
    super.key,
    required this.enquiry,
    this.organizationId = 'demo_corporate',
  });
  final CorporateAmcEnquiry enquiry;
  final String organizationId;

  @override
  State<CorporateAmcEnquiryDetailScreen> createState() =>
      _CorporateAmcEnquiryDetailScreenState();
}

class _CorporateAmcEnquiryDetailScreenState
    extends State<CorporateAmcEnquiryDetailScreen> {
  late final CorporateAmcEnquiryRepository _repository;
  late CorporateAmcEnquiry _enquiry;

  @override
  void initState() {
    super.initState();
    _repository = CorporateAmcEnquiryRepository(
      organizationId: widget.organizationId,
    );
    _enquiry = widget.enquiry;
  }

  Future<void> _advanceStatus() async {
    final next = switch (_enquiry.status) {
      CorporateAmcEnquiryStatus.submitted =>
        CorporateAmcEnquiryStatus.underReview,
      CorporateAmcEnquiryStatus.underReview => CorporateAmcEnquiryStatus.quoted,
      CorporateAmcEnquiryStatus.quoted => CorporateAmcEnquiryStatus.accepted,
      CorporateAmcEnquiryStatus.accepted => null,
      CorporateAmcEnquiryStatus.draft => CorporateAmcEnquiryStatus.submitted,
    };
    if (next == null) return;
    final updated = await _repository.updateStatus(_enquiry.id, next);
    if (updated != null && mounted) setState(() => _enquiry = updated);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canAdvance = _enquiry.status != CorporateAmcEnquiryStatus.accepted;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.enquiryDetailsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const DemoModeBanner(),
          const SizedBox(height: AppSpacing.md),
          Text(
            _enquiry.providerName,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          _ReviewRow(label: l10n.enquiryIdLabel, value: _enquiry.id),
          _ReviewRow(label: l10n.equipmentLabel, value: _enquiry.equipment),
          _ReviewRow(label: l10n.amcBranchLabel, value: _enquiry.branch),
          _ReviewRow(label: l10n.amcFrequencyLabel, value: _enquiry.frequency),
          _ReviewRow(
            label: l10n.amcStatusLabel,
            value: _statusLabel(l10n, _enquiry.status),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.amcStatusTrackingTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          ...CorporateAmcEnquiryStatus.values
              .where((status) => status != CorporateAmcEnquiryStatus.draft)
              .map(
                (status) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    status.index <= _enquiry.status.index
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: status.index <= _enquiry.status.index
                        ? AppColors.success
                        : AppColors.textSecondary,
                  ),
                  title: Text(_statusLabel(l10n, status)),
                ),
              ),
          if (canAdvance) ...[
            const SizedBox(height: AppSpacing.md),
            AppPrimaryButton(
              label: l10n.simulateNextStatusButton,
              icon: Icons.update,
              onPressed: _advanceStatus,
            ),
          ],
        ],
      ),
    );
  }
}

String _statusLabel(AppLocalizations l10n, CorporateAmcEnquiryStatus status) {
  return switch (status) {
    CorporateAmcEnquiryStatus.draft => l10n.amcStatusDraft,
    CorporateAmcEnquiryStatus.submitted => l10n.amcStatusSubmitted,
    CorporateAmcEnquiryStatus.underReview => l10n.amcStatusUnderReview,
    CorporateAmcEnquiryStatus.quoted => l10n.amcStatusQuoted,
    CorporateAmcEnquiryStatus.accepted => l10n.amcStatusAccepted,
  };
}

class CorporateBranchesScreen extends StatelessWidget {
  const CorporateBranchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          l10n.branchesTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<List<CorporateBranch>>(
        future: const DemoCorporateRepository().loadBranches(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final branches = snapshot.data ?? const <CorporateBranch>[];
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: branches.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final b = branches[index];
              return ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.border),
                ),
                title: Text(
                  b.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  '${b.address}${b.contactPerson != null ? ' • ${b.contactPerson}' : ''}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class CorporateInvitationsScreen extends StatefulWidget {
  const CorporateInvitationsScreen({
    super.key,
    this.organizationId = 'demo_corporate',
  });

  final String organizationId;

  @override
  State<CorporateInvitationsScreen> createState() =>
      _CorporateInvitationsScreenState();
}

class _CorporateInvitationsScreenState
    extends State<CorporateInvitationsScreen> {
  late final DemoCorporateRepository _repository;
  late Future<List<CorporateInvitation>> _future;

  @override
  void initState() {
    super.initState();
    _repository = DemoCorporateRepository(
      organizationId: widget.organizationId,
    );
    _future = _repository.loadInvitations();
  }

  Future<void> _update(CorporateInvitation invitation, String status) async {
    await _repository.updateInvitationStatus(invitation.id, status);
    if (!mounted) return;
    setState(() {
      _future = _repository.loadInvitations();
    });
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
          l10n.invitationsTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<List<CorporateInvitation>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final invitations = snapshot.data ?? const <CorporateInvitation>[];
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: invitations.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final inv = invitations[index];
              return WorkspacePanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          inv.provider,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          inv.status,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      children: [
                        TextButton(
                          onPressed: () => _update(inv, 'Accepted'),
                          child: Text(l10n.acceptInvitationButton),
                        ),
                        TextButton(
                          onPressed: () => _update(inv, 'Rejected'),
                          child: Text(l10n.rejectInvitationButton),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
