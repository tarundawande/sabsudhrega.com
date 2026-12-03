import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../data/company_workspace_repository.dart';
import '../domain/company_workspace_models.dart';
import 'company_portfolio_screen.dart';
import 'company_support_screen.dart';
import 'company_settings_screen.dart';

class CompanyWorkspaceScreen extends StatefulWidget {
  const CompanyWorkspaceScreen({
    super.key,
    required this.companyId,
    this.initialTab = 0,
  });

  final String companyId;
  final int initialTab;

  @override
  State<CompanyWorkspaceScreen> createState() => _CompanyWorkspaceScreenState();
}

class _CompanyWorkspaceScreenState extends State<CompanyWorkspaceScreen>
    with SingleTickerProviderStateMixin {
  late final CompanyWorkspaceRepository _repository;
  late final TabController _tabs;
  late Future<CompanyWorkspaceSnapshot> _snapshot;

  static const _sections = <({IconData icon, CompanyWorkspaceKind kind})>[
    (icon: Icons.people_alt_outlined, kind: CompanyWorkspaceKind.lead),
    (icon: Icons.account_tree_outlined, kind: CompanyWorkspaceKind.service),
    (icon: Icons.receipt_long_outlined, kind: CompanyWorkspaceKind.invoice),
    (icon: Icons.autorenew_outlined, kind: CompanyWorkspaceKind.contract),
    (icon: Icons.insights_outlined, kind: CompanyWorkspaceKind.report),
  ];

  @override
  void initState() {
    super.initState();
    _repository = CompanyWorkspaceRepository(companyId: widget.companyId);
    _tabs = TabController(
      length: _sections.length,
      vsync: this,
      initialIndex: widget.initialTab,
    );
    _snapshot = _repository.load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _refresh() => setState(() => _snapshot = _repository.load());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.companyWorkspaceTitle),
        backgroundColor: AppColors.background,
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: [
            for (final section in _sections)
              Tab(text: _sectionTitle(l10n, section.kind)),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              final screen = switch (value) {
                'portfolio' => CompanyPortfolioScreen(
                  companyId: widget.companyId,
                ),
                'support' => CompanySupportScreen(companyId: widget.companyId),
                _ => CompanySettingsScreen(companyId: widget.companyId),
              };
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => screen));
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'portfolio',
                child: Text(l10n.companyPortfolioReviews),
              ),
              PopupMenuItem(
                value: 'support',
                child: Text(l10n.companySupportComplaints),
              ),
              PopupMenuItem(
                value: 'settings',
                child: Text(l10n.companySettingsTitle),
              ),
            ],
          ),
        ],
      ),
      body: FutureBuilder<CompanyWorkspaceSnapshot>(
        future: _snapshot,
        builder: (context, state) {
          if (state.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.hasError || !state.hasData) {
            return Center(child: Text(l10n.companyWorkspaceLoadError));
          }
          return TabBarView(
            controller: _tabs,
            children: [
              _WorkspaceList(
                items: state.data!.items,
                kinds: const [
                  CompanyWorkspaceKind.lead,
                  CompanyWorkspaceKind.customer,
                ],
                repository: _repository,
                onChanged: _refresh,
                l10n: l10n,
              ),
              _WorkspaceList(
                items: state.data!.items,
                kinds: const [
                  CompanyWorkspaceKind.service,
                  CompanyWorkspaceKind.branch,
                  CompanyWorkspaceKind.portfolio,
                  CompanyWorkspaceKind.subscription,
                ],
                repository: _repository,
                onChanged: _refresh,
                l10n: l10n,
              ),
              _WorkspaceList(
                items: state.data!.items,
                kinds: const [
                  CompanyWorkspaceKind.quote,
                  CompanyWorkspaceKind.invoice,
                  CompanyWorkspaceKind.expense,
                ],
                repository: _repository,
                onChanged: _refresh,
                l10n: l10n,
              ),
              _WorkspaceList(
                items: state.data!.items,
                kinds: const [CompanyWorkspaceKind.contract],
                repository: _repository,
                onChanged: _refresh,
                l10n: l10n,
              ),
              _WorkspaceList(
                items: state.data!.items,
                kinds: const [
                  CompanyWorkspaceKind.report,
                  CompanyWorkspaceKind.notification,
                ],
                repository: _repository,
                onChanged: _refresh,
                l10n: l10n,
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addItem(context),
        backgroundColor: AppColors.brand,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(l10n.companyAddRecord),
      ),
    );
  }

  Future<void> _addItem(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final title = TextEditingController();
    final subtitle = TextEditingController();
    final detail = TextEditingController();
    final kinds = _addableKinds(_tabs.index);
    var kind = kinds.first;
    final created = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.companyAddRecordTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: InputDecoration(
                  labelText: l10n.companyNameTitleLabel,
                ),
              ),
              TextField(
                controller: subtitle,
                decoration: InputDecoration(
                  labelText: l10n.companySummaryLabel,
                ),
              ),
              TextField(
                controller: detail,
                decoration: InputDecoration(
                  labelText: l10n.companyDetailsLabel,
                ),
              ),
              DropdownButtonFormField<CompanyWorkspaceKind>(
                initialValue: kind,
                decoration: InputDecoration(
                  labelText: l10n.companyRecordTypeLabel,
                ),
                items: [
                  for (final option in kinds)
                    DropdownMenuItem(
                      value: option,
                      child: Text(_kindLabel(l10n, option)),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) kind = value;
                },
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
              if (title.text.trim().isEmpty) return;
              await _repository.add(
                kind: kind,
                title: title.text.trim(),
                subtitle: subtitle.text.trim().isEmpty
                    ? l10n.companyCreatedLocally
                    : subtitle.text.trim(),
                detail: detail.text.trim().isEmpty
                    ? l10n.companyFollowUpRequired
                    : detail.text.trim(),
              );
              if (context.mounted) Navigator.pop(context, true);
            },
            child: Text(l10n.companySave),
          ),
        ],
      ),
    );
    title.dispose();
    subtitle.dispose();
    detail.dispose();
    if (created == true && mounted) _refresh();
  }

  List<CompanyWorkspaceKind> _addableKinds(int tab) => switch (tab) {
    0 => const [CompanyWorkspaceKind.lead, CompanyWorkspaceKind.customer],
    1 => const [
      CompanyWorkspaceKind.service,
      CompanyWorkspaceKind.branch,
      CompanyWorkspaceKind.portfolio,
      CompanyWorkspaceKind.subscription,
    ],
    2 => const [
      CompanyWorkspaceKind.quote,
      CompanyWorkspaceKind.invoice,
      CompanyWorkspaceKind.expense,
    ],
    3 => const [CompanyWorkspaceKind.contract],
    _ => const [CompanyWorkspaceKind.report, CompanyWorkspaceKind.notification],
  };

  String _kindLabel(AppLocalizations l10n, CompanyWorkspaceKind kind) =>
      switch (kind) {
        CompanyWorkspaceKind.lead => l10n.companyCrmLeadLabel,
        CompanyWorkspaceKind.customer => l10n.customerLabel,
        CompanyWorkspaceKind.subscription => l10n.subscriptionLabel,
        CompanyWorkspaceKind.branch => l10n.branchLabel,
        CompanyWorkspaceKind.service => l10n.serviceLabel,
        CompanyWorkspaceKind.portfolio => l10n.portfolioLabel,
        CompanyWorkspaceKind.quote => l10n.quoteLabel,
        CompanyWorkspaceKind.invoice => l10n.invoiceLabel,
        CompanyWorkspaceKind.expense => l10n.expenseLabel,
        CompanyWorkspaceKind.contract => l10n.amcContractLabel,
        CompanyWorkspaceKind.report => l10n.reportLabel,
        CompanyWorkspaceKind.notification => l10n.notificationLabel,
      };

  String _sectionTitle(AppLocalizations l10n, CompanyWorkspaceKind kind) =>
      switch (kind) {
        CompanyWorkspaceKind.lead => l10n.companyWorkspaceCrmLeads,
        CompanyWorkspaceKind.service => l10n.companyWorkspaceServicesBranches,
        CompanyWorkspaceKind.invoice => l10n.companyWorkspaceFinance,
        CompanyWorkspaceKind.contract => l10n.companyWorkspaceAmcMaintenance,
        CompanyWorkspaceKind.report => l10n.companyWorkspaceReports,
        _ => l10n.companyWorkspaceReports,
      };
}

class _WorkspaceList extends StatelessWidget {
  const _WorkspaceList({
    required this.items,
    required this.kinds,
    required this.repository,
    required this.onChanged,
    required this.l10n,
  });

  final List<CompanyWorkspaceItem> items;
  final List<CompanyWorkspaceKind> kinds;
  final CompanyWorkspaceRepository repository;
  final VoidCallback onChanged;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final visible = items.where((item) => kinds.contains(item.kind)).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        _SummaryStrip(items: visible, l10n: l10n),
        const SizedBox(height: 12),
        if (visible.isEmpty)
          Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: Text(l10n.companyNoRecords)),
          ),
        for (final item in visible)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _WorkspaceCard(
              item: item,
              repository: repository,
              onChanged: onChanged,
              l10n: l10n,
            ),
          ),
      ],
    );
  }
}

class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip({required this.items, required this.l10n});
  final List<CompanyWorkspaceItem> items;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final active = items.where((item) => item.active).length;
    final amount = items.fold<double>(0, (total, item) => total + item.amount);
    return Card(
      elevation: 0,
      color: AppColors.accentSurface,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            _Stat(label: l10n.companyRecordsLabel, value: '${items.length}'),
            _Stat(label: l10n.companyActiveLabel, value: '$active'),
            _Stat(
              label: 'Value',
              value: amount == 0
                  ? l10n.companyQuoteLabel
                  : '₹${amount.toStringAsFixed(0)}',
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.brand,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    ),
  );
}

class _WorkspaceCard extends StatelessWidget {
  const _WorkspaceCard({
    required this.item,
    required this.repository,
    required this.onChanged,
    required this.l10n,
  });
  final CompanyWorkspaceItem item;
  final CompanyWorkspaceRepository repository;
  final VoidCallback onChanged;
  final AppLocalizations l10n;

  IconData get _icon => switch (item.kind) {
    CompanyWorkspaceKind.lead => Icons.person_search_outlined,
    CompanyWorkspaceKind.customer => Icons.business_outlined,
    CompanyWorkspaceKind.subscription => Icons.verified_outlined,
    CompanyWorkspaceKind.branch => Icons.location_on_outlined,
    CompanyWorkspaceKind.service => Icons.build_outlined,
    CompanyWorkspaceKind.portfolio => Icons.collections_bookmark_outlined,
    CompanyWorkspaceKind.quote => Icons.request_quote_outlined,
    CompanyWorkspaceKind.invoice => Icons.receipt_long_outlined,
    CompanyWorkspaceKind.expense => Icons.payments_outlined,
    CompanyWorkspaceKind.contract => Icons.autorenew_outlined,
    CompanyWorkspaceKind.report => Icons.insights_outlined,
    CompanyWorkspaceKind.notification => Icons.notifications_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      child: ListTile(
        isThreeLine: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        leading: CircleAvatar(
          backgroundColor: item.active
              ? AppColors.accentSurface
              : Colors.grey.shade200,
          child: Icon(
            _icon,
            color: item.active ? AppColors.brand : Colors.grey,
          ),
        ),
        title: Text(
          item.title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text('${item.subtitle}\n${item.detail} · ${item.branch}'),
        trailing: PopupMenuButton<String>(
          onSelected: (action) => _apply(context, action),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'advance',
              child: Text(l10n.companyAdvanceStatus),
            ),
            PopupMenuItem(
              value: 'toggle',
              child: Text(l10n.companyToggleActive),
            ),
            PopupMenuItem(
              value: 'note',
              child: Text(l10n.companyOpenDetailNote),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _apply(BuildContext context, String action) async {
    if (action == 'toggle') {
      await repository.toggleActive(item.id);
      onChanged();
      return;
    }
    if (action == 'advance') {
      const next = <String, String>{
        'New': 'Contacted',
        'Contacted': 'Quoted',
        'Quoted': 'Scheduled',
        'Scheduled': 'In progress',
        'In progress': 'Completed',
        'Pending payment': 'Paid',
        'Submitted': 'Approved',
        'Draft': 'Published',
        'Sent': 'Accepted',
      };
      await repository.updateStatus(item.id, next[item.status] ?? 'Reviewed');
      onChanged();
      return;
    }
    if (context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(item.title),
          content: Text(
            '${item.detail}\n\n${l10n.companyStatusLabel}: ${item.status}\n${l10n.companyBranchLabel}: ${item.branch}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.companyClose),
            ),
          ],
        ),
      );
    }
  }
}
