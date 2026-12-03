import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../data/company_marketplace_repository.dart';
import '../domain/company_marketplace_models.dart';
import '../../customer/data/marketplace_store.dart';
import '../../workforce/data/workforce_repository.dart';

class CompanyMarketplaceScreen extends StatefulWidget {
  const CompanyMarketplaceScreen({super.key, required this.accountId});
  final String accountId;

  @override
  State<CompanyMarketplaceScreen> createState() =>
      _CompanyMarketplaceScreenState();
}

class _CompanyMarketplaceScreenState extends State<CompanyMarketplaceScreen>
    with SingleTickerProviderStateMixin {
  late final CompanyMarketplaceRepository _repository;
  late final TabController _tabs;
  late Future<List<CompanyMarketplaceLead>> _leads;
  late Future<List<CompanyMarketplaceJob>> _jobs;
  late Future<List<CompanyMarketplaceLead>> _history;

  @override
  void initState() {
    super.initState();
    _repository = CompanyMarketplaceRepository(
      identity: CompanyMarketplaceIdentity.forAccount(widget.accountId),
    );
    _tabs = TabController(length: 3, vsync: this);
    _refresh();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _refresh() {
    _leads = _repository.leads();
    _jobs = _repository.jobs();
    _history = _repository.history();
  }

  void _reload() => setState(_refresh);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.companyMarketplaceTitle),
        backgroundColor: AppColors.background,
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(text: l10n.companyLeadOffers),
            Tab(text: l10n.companyAcceptedJobs),
            Tab(text: l10n.companyHistory),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          FutureBuilder<List<CompanyMarketplaceLead>>(
            future: _leads,
            builder: (context, snapshot) => snapshot.hasError
                ? _LoadFailure(onRetry: _reload, l10n: l10n)
                : _ListBody(
                    empty: l10n.companyNoEligibleOffers,
                    children: [
                      for (final lead
                          in snapshot.data ?? const <CompanyMarketplaceLead>[])
                        _LeadCard(
                          lead: lead,
                          repository: _repository,
                          onChanged: _reload,
                          l10n: l10n,
                        ),
                    ],
                  ),
          ),
          FutureBuilder<List<CompanyMarketplaceJob>>(
            future: _jobs,
            builder: (context, snapshot) => snapshot.hasError
                ? _LoadFailure(onRetry: _reload, l10n: l10n)
                : _ListBody(
                    empty: l10n.companyNoAcceptedJobs,
                    children: [
                      for (final job
                          in snapshot.data ?? const <CompanyMarketplaceJob>[])
                        _JobCard(
                          job: job,
                          repository: _repository,
                          companyId: widget.accountId,
                          onChanged: _reload,
                          l10n: l10n,
                        ),
                    ],
                  ),
          ),
          FutureBuilder<List<CompanyMarketplaceLead>>(
            future: _history,
            builder: (context, snapshot) => snapshot.hasError
                ? _LoadFailure(onRetry: _reload, l10n: l10n)
                : _ListBody(
                    empty: l10n.companyNoHandledOffers,
                    children: [
                      for (final lead
                          in snapshot.data ?? const <CompanyMarketplaceLead>[])
                        _HistoryCard(lead: lead),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _ListBody extends StatelessWidget {
  const _ListBody({required this.empty, required this.children});
  final String empty;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: children.isEmpty
        ? [Padding(padding: const EdgeInsets.all(24), child: Text(empty))]
        : [
            for (final child in children)
              Padding(padding: const EdgeInsets.only(bottom: 10), child: child),
          ],
  );
}

class _LoadFailure extends StatelessWidget {
  const _LoadFailure({required this.onRetry, required this.l10n});

  final VoidCallback onRetry;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Center(
    child: FilledButton.icon(
      onPressed: onRetry,
      icon: const Icon(Icons.refresh),
      label: Text(l10n.companyRetryMarketplace),
    ),
  );
}

class _LeadCard extends StatelessWidget {
  const _LeadCard({
    required this.lead,
    required this.repository,
    required this.onChanged,
    required this.l10n,
  });
  final CompanyMarketplaceLead lead;
  final CompanyMarketplaceRepository repository;
  final VoidCallback onChanged;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    child: ListTile(
      isThreeLine: true,
      leading: const Icon(Icons.assignment_outlined, color: AppColors.brand),
      title: Text(
        lead.requirement.input.title,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${lead.requirement.input.category} · ${lead.requirement.input.area}\n${l10n.companyConsentLabel}: ${lead.requirement.input.channels.map((channel) => channel.name).join(', ')}',
      ),
      trailing: Wrap(
        spacing: 4,
        children: [
          IconButton(
            tooltip: l10n.companyDecline,
            onPressed: () => _respond(context, LeadAction.decline),
            icon: const Icon(Icons.close),
          ),
          IconButton(
            tooltip: l10n.companyAcceptOffer,
            onPressed: () => _respond(context, LeadAction.accept),
            icon: const Icon(Icons.check, color: AppColors.success),
          ),
        ],
      ),
    ),
  );

  Future<void> _respond(BuildContext context, LeadAction action) async {
    try {
      await repository.respond(lead, action);
      onChanged();
    } on Object catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({
    required this.job,
    required this.repository,
    required this.companyId,
    required this.onChanged,
    required this.l10n,
  });
  final CompanyMarketplaceJob job;
  final CompanyMarketplaceRepository repository;
  final String companyId;
  final VoidCallback onChanged;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    child: ListTile(
      isThreeLine: true,
      leading: const Icon(Icons.work_outline, color: AppColors.brand),
      title: Text(
        job.requirement.input.title,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${job.requirement.state.name}\n${job.contactGranted ? l10n.companyAuthorizedChannels : l10n.companyContactScoped}',
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (action) => _perform(context, action),
        itemBuilder: (context) => [
          for (final action in const [
            JobAction.issueQuote,
            JobAction.confirmBooking,
            JobAction.proposeSlot,
            JobAction.startWork,
            JobAction.workReport,
          ].where(job.requirement.actions(DateTime.now()).contains))
            PopupMenuItem(value: action.name, child: Text(action.name)),
          PopupMenuItem(
            value: 'dispatch',
            child: Text(l10n.companySendToDispatch),
          ),
        ],
      ),
    ),
  );

  Future<void> _perform(BuildContext context, String actionName) async {
    try {
      if (actionName == 'dispatch') {
        await WorkforceRepository(companyId: companyId).addMarketplaceJob(
          buyerId: job.buyerId,
          requirement: job.requirement,
          providerId: job.providerId,
          actorRole: 'companyAdmin',
        );
        onChanged();
        return;
      }
      final action = JobAction.values.byName(actionName);
      await repository.perform(
        job,
        action,
        text: action == JobAction.workReport
            ? 'Company work report submitted for review.'
            : '',
        slot: action == JobAction.proposeSlot
            ? DateTime.now().add(const Duration(days: 2))
            : null,
        visitPaise: action == JobAction.issueQuote ? 250000 : null,
        expiryDays: action == JobAction.issueQuote ? 7 : null,
      );
      onChanged();
    } on Object catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.lead});

  final CompanyMarketplaceLead lead;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    child: ListTile(
      leading: const Icon(Icons.history, color: AppColors.brand),
      title: Text(
        lead.requirement.input.title,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${lead.historyLabel} · ${lead.requirement.input.category} · ${lead.requirement.input.area}',
      ),
    ),
  );
}
