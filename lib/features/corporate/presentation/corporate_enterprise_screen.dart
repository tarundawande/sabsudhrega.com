import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../data/corporate_enterprise_repository.dart';
import '../domain/corporate_enterprise_models.dart';

class CorporateEnterpriseScreen extends StatefulWidget {
  const CorporateEnterpriseScreen({
    super.key,
    required this.organizationId,
    this.initialTab = 0,
    this.organizationName,
    this.onInvitations,
    this.onNotifications,
    this.onContracts,
    this.onProfile,
  });

  final String organizationId;
  final int initialTab;
  final String? organizationName;
  final VoidCallback? onInvitations;
  final VoidCallback? onNotifications;
  final VoidCallback? onContracts;
  final VoidCallback? onProfile;

  @override
  State<CorporateEnterpriseScreen> createState() =>
      _CorporateEnterpriseScreenState();
}

class _CorporateEnterpriseScreenState extends State<CorporateEnterpriseScreen>
    with SingleTickerProviderStateMixin {
  late final CorporateEnterpriseRepository _repository;
  late final TabController _tabs;
  late Future<CorporateEnterpriseSnapshot> _snapshot;

  static const _tabsData = <({String title, String hi, IconData icon})>[
    (title: 'Overview', hi: 'सारांश', icon: Icons.dashboard_outlined),
    (title: 'Requests', hi: 'अनुरोध', icon: Icons.assignment_outlined),
    (
      title: 'Facilities',
      hi: 'सुविधाएँ और संपत्ति',
      icon: Icons.precision_manufacturing_outlined,
    ),
    (title: 'Approvals', hi: 'अनुमोदन', icon: Icons.rule_outlined),
    (title: 'Finance', hi: 'वित्त', icon: Icons.account_balance_outlined),
    (title: 'Vendors & team', hi: 'वेंडर और टीम', icon: Icons.groups_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _repository = CorporateEnterpriseRepository(
      organizationId: widget.organizationId,
    );
    _tabs = TabController(
      length: _tabsData.length,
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

  void _refresh() {
    setState(() {
      _snapshot = _repository.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isHindi = Localizations.localeOf(context).languageCode == 'hi';
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          widget.organizationName?.isNotEmpty == true
              ? widget.organizationName!
              : (isHindi ? 'कॉर्पोरेट कार्यक्षेत्र' : 'Corporate workspace'),
        ),
        actions: [
          if (widget.onNotifications != null)
            IconButton(
              tooltip: isHindi ? 'सूचनाएँ' : 'Notifications',
              onPressed: widget.onNotifications,
              icon: const Icon(Icons.notifications_none),
            ),
        ],
        backgroundColor: AppColors.background,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(68),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: DropdownButtonFormField<int>(
              initialValue: _tabs.index,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: isHindi ? 'मॉड्यूल' : 'Workspace section',
                prefixIcon: Icon(_tabsData[_tabs.index].icon),
              ),
              items: [
                for (var index = 0; index < _tabsData.length; index++)
                  DropdownMenuItem(
                    value: index,
                    child: Text(
                      isHindi ? _tabsData[index].hi : _tabsData[index].title,
                    ),
                  ),
              ],
              onChanged: (index) {
                if (index == null) return;
                _tabs.animateTo(index);
                setState(() {});
              },
            ),
          ),
        ),
      ),
      body: FutureBuilder<CorporateEnterpriseSnapshot>(
        future: _snapshot,
        builder: (context, state) {
          if (state.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.hasError || !state.hasData) {
            return const Center(
              child: Text('Unable to load organization records.'),
            );
          }
          final records = state.data!.records;
          return TabBarView(
            controller: _tabs,
            children: [
              _Overview(
                records: records,
                onServiceRequest: _addRecord,
                onAddAsset: _addAsset,
                onAddBranch: _addBranch,
                onReviewApprovals: () => _tabs.animateTo(3),
                onInvitations: widget.onInvitations,
                organizationName: widget.organizationName,
                onSelectTab: _tabs.animateTo,
                onNotifications: widget.onNotifications,
                onContracts: widget.onContracts,
                onProfile: widget.onProfile,
              ),
              _RecordList(
                records: records,
                kinds: const [
                  CorporateRecordKind.request,
                  CorporateRecordKind.maintenance,
                ],
                repository: _repository,
                onChanged: _refresh,
              ),
              _RecordList(
                records: records,
                kinds: const [
                  CorporateRecordKind.branch,
                  CorporateRecordKind.asset,
                  CorporateRecordKind.contract,
                ],
                repository: _repository,
                onChanged: _refresh,
              ),
              _RecordList(
                records: records,
                kinds: const [
                  CorporateRecordKind.approval,
                  CorporateRecordKind.expense,
                  CorporateRecordKind.purchaseOrder,
                ],
                repository: _repository,
                onChanged: _refresh,
              ),
              _RecordList(
                records: records,
                kinds: const [
                  CorporateRecordKind.invoice,
                  CorporateRecordKind.expense,
                  CorporateRecordKind.purchaseOrder,
                  CorporateRecordKind.report,
                ],
                repository: _repository,
                onChanged: _refresh,
              ),
              _RecordList(
                records: records,
                kinds: const [
                  CorporateRecordKind.vendor,
                  CorporateRecordKind.teamMember,
                  CorporateRecordKind.review,
                  CorporateRecordKind.notification,
                ],
                repository: _repository,
                onChanged: _refresh,
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addRecord(BuildContext context) async {
    var title = '';
    var detail = '';
    final created = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create corporate service request'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'The request uses the canonical marketplace lifecycle with in-app consent. Internal approval remains separate from provider acceptance.',
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Problem / request title',
                ),
                onChanged: (value) => title = value,
              ),
              TextField(
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Description'),
                onChanged: (value) => detail = value,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (title.trim().length < 3 || detail.trim().length < 10) {
                return;
              }
              await _repository.add(
                kind: CorporateRecordKind.request,
                title: title.trim(),
                subtitle: 'Plant 1 · Both providers',
                detail: detail.trim(),
                status: 'Pending approval',
                assetId: 'asset-ac-1',
                providerId: null,
              );
              if (context.mounted) Navigator.pop(context, true);
            },
            child: const Text('Submit for approval'),
          ),
        ],
      ),
    );
    if (created == true && mounted) {
      _refresh();
    }
  }

  Future<void> _addAsset(BuildContext context) => _addSimpleRecord(
    context,
    kind: CorporateRecordKind.asset,
    title: 'Add asset',
    titleLabel: 'Asset name',
    detailLabel: 'Asset details',
    subtitle: 'New organization asset',
    status: 'Covered',
  );

  Future<void> _addBranch(BuildContext context) => _addSimpleRecord(
    context,
    kind: CorporateRecordKind.branch,
    title: 'Add branch',
    titleLabel: 'Branch name',
    detailLabel: 'Address or operating details',
    subtitle: 'New organization branch',
    status: 'Active',
  );

  Future<void> _addSimpleRecord(
    BuildContext context, {
    required CorporateRecordKind kind,
    required String title,
    required String titleLabel,
    required String detailLabel,
    required String subtitle,
    required String status,
  }) async {
    var name = '';
    var detail = '';
    final created = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(labelText: titleLabel),
              onChanged: (value) => name = value,
            ),
            TextField(
              decoration: InputDecoration(labelText: detailLabel),
              maxLines: 2,
              onChanged: (value) => detail = value,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (name.trim().length < 2 || detail.trim().isEmpty) {
                return;
              }
              await _repository.add(
                kind: kind,
                title: name.trim(),
                subtitle: subtitle,
                detail: detail.trim(),
                status: status,
              );
              if (context.mounted) Navigator.pop(context, true);
            },
            child: const Text('Save locally'),
          ),
        ],
      ),
    );
    if (created == true && mounted) _refresh();
  }
}

class _Overview extends StatefulWidget {
  const _Overview({
    required this.records,
    required this.onServiceRequest,
    required this.onAddAsset,
    required this.onAddBranch,
    required this.onReviewApprovals,
    required this.organizationName,
    required this.onSelectTab,
    this.onInvitations,
    this.onNotifications,
    this.onContracts,
    this.onProfile,
  });
  final List<CorporateRecord> records;
  final Future<void> Function(BuildContext) onServiceRequest;
  final Future<void> Function(BuildContext) onAddAsset;
  final Future<void> Function(BuildContext) onAddBranch;
  final VoidCallback onReviewApprovals;
  final String? organizationName;
  final ValueChanged<int> onSelectTab;
  final VoidCallback? onInvitations;
  final VoidCallback? onNotifications;
  final VoidCallback? onContracts;
  final VoidCallback? onProfile;

  @override
  State<_Overview> createState() => _OverviewState();
}

class _OverviewState extends State<_Overview> {
  String _branchId = '';

  @override
  Widget build(BuildContext context) {
    final isHindi = Localizations.localeOf(context).languageCode == 'hi';
    final branchRecords = widget.records
        .where((record) => record.kind == CorporateRecordKind.branch)
        .toList();
    final branchNames = <String, String>{
      for (final record in branchRecords) record.branchId: record.title,
    };
    final visibleRecords = widget.records
        .where((record) => _branchId.isEmpty || record.branchId == _branchId)
        .toList();
    final records = visibleRecords;
    final branches = records
        .where(
          (record) =>
              record.kind == CorporateRecordKind.branch && record.active,
        )
        .length;
    final assets = records
        .where(
          (record) => record.kind == CorporateRecordKind.asset && record.active,
        )
        .length;
    final requests = records
        .where(
          (record) =>
              record.kind == CorporateRecordKind.request && record.active,
        )
        .length;
    final approvals = records
        .where(
          (record) =>
              record.kind == CorporateRecordKind.approval &&
              record.status == 'Pending',
        )
        .length;
    final maintenance = records
        .where(
          (record) =>
              record.kind == CorporateRecordKind.maintenance &&
              record.status == 'Upcoming',
        )
        .length;
    final overdue = records
        .where(
          (record) =>
              record.kind == CorporateRecordKind.maintenance &&
              record.status == 'Overdue',
        )
        .length;
    final amc = records
        .where(
          (record) =>
              record.kind == CorporateRecordKind.contract &&
              record.status == 'Active',
        )
        .length;
    final outstanding = records
        .where(
          (record) =>
              record.kind == CorporateRecordKind.invoice &&
              record.status == 'Outstanding',
        )
        .fold<double>(0, (sum, record) => sum + record.amount);
    final spend = records
        .where((record) => record.kind == CorporateRecordKind.expense)
        .fold<double>(0, (sum, record) => sum + record.amount);
    final copy = isHindi
        ? const _CorporateCopy.hindi()
        : const _CorporateCopy.english();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        _OrganizationHeader(
          name: widget.organizationName ?? copy.workspace,
          branchId: _branchId,
          branchNames: branchNames,
          onBranchChanged: (value) => setState(() => _branchId = value ?? ''),
          copy: copy,
        ),
        const SizedBox(height: 18),
        _SectionTitle(title: copy.overview),
        const SizedBox(height: 8),
        _MetricGrid(
          values: [
            (copy.branches, '$branches'),
            (copy.assets, '$assets'),
            (copy.activeRequests, '$requests'),
            (copy.pendingApprovals, '$approvals'),
            (copy.scheduledMaintenance, '$maintenance'),
            (copy.overdueMaintenance, '$overdue'),
            (copy.activeAmc, '$amc'),
            (copy.outstanding, '₹${outstanding.toStringAsFixed(0)}'),
            (copy.monthlySpend, '₹${spend.toStringAsFixed(0)}'),
          ],
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: () => widget.onServiceRequest(context),
          icon: const Icon(Icons.add_task),
          label: Text(copy.createRequest),
        ),
        const SizedBox(height: 18),
        _SectionTitle(title: copy.modules),
        const SizedBox(height: 8),
        _ModuleGrid(
          modules: [
            _ModuleItem(
              copy.serviceRequests,
              Icons.assignment_outlined,
              () => widget.onSelectTab(1),
            ),
            _ModuleItem(
              copy.facilities,
              Icons.account_tree_outlined,
              () => widget.onSelectTab(2),
            ),
            _ModuleItem(
              copy.assets,
              Icons.precision_manufacturing_outlined,
              () => widget.onSelectTab(2),
            ),
            _ModuleItem(
              copy.addAsset,
              Icons.add_box_outlined,
              () => widget.onAddAsset(context),
            ),
            _ModuleItem(
              copy.addBranch,
              Icons.add_business_outlined,
              () => widget.onAddBranch(context),
            ),
            _ModuleItem(
              copy.approvals,
              Icons.rule_outlined,
              widget.onReviewApprovals,
            ),
            _ModuleItem(
              copy.maintenance,
              Icons.event_repeat_outlined,
              () => widget.onSelectTab(1),
            ),
            _ModuleItem(
              copy.contracts,
              Icons.description_outlined,
              widget.onContracts,
            ),
            _ModuleItem(
              copy.vendors,
              Icons.storefront_outlined,
              () => widget.onSelectTab(5),
            ),
            _ModuleItem(
              copy.finance,
              Icons.account_balance_outlined,
              () => widget.onSelectTab(4),
            ),
            _ModuleItem(
              copy.purchaseOrders,
              Icons.shopping_cart_outlined,
              () => widget.onSelectTab(4),
            ),
            _ModuleItem(
              copy.expenses,
              Icons.payments_outlined,
              () => widget.onSelectTab(4),
            ),
            _ModuleItem(
              copy.reports,
              Icons.insights_outlined,
              () => widget.onSelectTab(4),
            ),
            _ModuleItem(
              copy.team,
              Icons.groups_outlined,
              () => widget.onSelectTab(5),
            ),
            _ModuleItem(
              copy.notifications,
              Icons.notifications_none,
              widget.onNotifications,
            ),
            _ModuleItem(
              copy.settings,
              Icons.settings_outlined,
              widget.onProfile,
            ),
          ],
        ),
        const SizedBox(height: 18),
        _SectionTitle(title: copy.recentActivity),
        const SizedBox(height: 4),
        for (final record in records.reversed.take(5))
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.history_outlined, color: AppColors.brand),
            title: Text(record.title),
            subtitle: Text('${record.status} · ${record.subtitle}'),
          ),
      ],
    );
  }
}

class _CorporateCopy {
  const _CorporateCopy.english()
    : workspace = 'Corporate workspace',
      overview = 'Operational overview',
      branches = 'Branches',
      assets = 'Assets',
      activeRequests = 'Active requests',
      pendingApprovals = 'Pending approvals',
      scheduledMaintenance = 'Scheduled maintenance',
      overdueMaintenance = 'Overdue maintenance',
      activeAmc = 'Active AMC',
      outstanding = 'Outstanding',
      monthlySpend = 'Monthly spend',
      createRequest = 'Create service request',
      addAsset = 'Add asset',
      addBranch = 'Add branch',
      modules = 'Quick access',
      serviceRequests = 'Service requests',
      facilities = 'Branches & facilities',
      approvals = 'Approvals',
      maintenance = 'Preventive maintenance',
      contracts = 'AMC & contracts',
      vendors = 'Vendors',
      finance = 'Invoices & payments',
      purchaseOrders = 'Purchase orders',
      expenses = 'Expenses',
      reports = 'Reports & analytics',
      team = 'Team management',
      notifications = 'Notifications',
      settings = 'Settings & support',
      recentActivity = 'Recent activity',
      allBranches = 'All branches';

  const _CorporateCopy.hindi()
    : workspace = 'कॉर्पोरेट कार्यक्षेत्र',
      overview = 'ऑपरेशनल सारांश',
      branches = 'शाखाएँ',
      assets = 'संपत्तियाँ',
      activeRequests = 'सक्रिय अनुरोध',
      pendingApprovals = 'लंबित अनुमोदन',
      scheduledMaintenance = 'निर्धारित रखरखाव',
      overdueMaintenance = 'अतिदेय रखरखाव',
      activeAmc = 'सक्रिय AMC',
      outstanding = 'बकाया',
      monthlySpend = 'मासिक खर्च',
      createRequest = 'सेवा अनुरोध बनाएँ',
      addAsset = 'संपत्ति जोड़ें',
      addBranch = 'शाखा जोड़ें',
      modules = 'त्वरित पहुँच',
      serviceRequests = 'सेवा अनुरोध',
      facilities = 'शाखाएँ और सुविधाएँ',
      approvals = 'अनुमोदन',
      maintenance = 'निवारक रखरखाव',
      contracts = 'AMC और अनुबंध',
      vendors = 'वेंडर',
      finance = 'इनवॉइस और भुगतान',
      purchaseOrders = 'खरीद आदेश',
      expenses = 'खर्च',
      reports = 'रिपोर्ट और विश्लेषण',
      team = 'टीम प्रबंधन',
      notifications = 'सूचनाएँ',
      settings = 'सेटिंग्स और सहायता',
      recentActivity = 'हाल की गतिविधि',
      allBranches = 'सभी शाखाएँ';

  final String workspace;
  final String overview;
  final String branches;
  final String assets;
  final String activeRequests;
  final String pendingApprovals;
  final String scheduledMaintenance;
  final String overdueMaintenance;
  final String activeAmc;
  final String outstanding;
  final String monthlySpend;
  final String createRequest;
  final String addAsset;
  final String addBranch;
  final String modules;
  final String serviceRequests;
  final String facilities;
  final String approvals;
  final String maintenance;
  final String contracts;
  final String vendors;
  final String finance;
  final String purchaseOrders;
  final String expenses;
  final String reports;
  final String team;
  final String notifications;
  final String settings;
  final String recentActivity;
  final String allBranches;
}

class _OrganizationHeader extends StatelessWidget {
  const _OrganizationHeader({
    required this.name,
    required this.branchId,
    required this.branchNames,
    required this.onBranchChanged,
    required this.copy,
  });
  final String name;
  final String branchId;
  final Map<String, String> branchNames;
  final ValueChanged<String?> onBranchChanged;
  final _CorporateCopy copy;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppColors.accentSurface,
            foregroundColor: AppColors.brand,
            child: Icon(Icons.business_outlined),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: Theme.of(context).textTheme.titleLarge),
                Text(
                  copy.workspace,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(
        initialValue: branchId,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: copy.branches,
          prefixIcon: const Icon(Icons.account_tree_outlined),
        ),
        items: [
          DropdownMenuItem(value: '', child: Text(copy.allBranches)),
          ...branchNames.entries.map(
            (entry) =>
                DropdownMenuItem(value: entry.key, child: Text(entry.value)),
          ),
        ],
        onChanged: onBranchChanged,
      ),
    ],
  );
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.values});
  final List<(String, String)> values;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final gap = 8.0;
      final columns = constraints.maxWidth >= 300 ? 2 : 1;
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final value in values)
            SizedBox(
              width: width,
              child: _CorporateMetric(label: value.$1, value: value.$2),
            ),
        ],
      );
    },
  );
}

class _CorporateMetric extends StatelessWidget {
  const _CorporateMetric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 92),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.brand,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) =>
      Text(title, style: Theme.of(context).textTheme.titleLarge);
}

class _ModuleItem {
  const _ModuleItem(this.label, this.icon, this.onTap);
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
}

class _ModuleGrid extends StatelessWidget {
  const _ModuleGrid({required this.modules});
  final List<_ModuleItem> modules;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final gap = 8.0;
      final columns = constraints.maxWidth >= 420 ? 3 : 2;
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final module in modules)
            SizedBox(
              width: width,
              child: OutlinedButton.icon(
                onPressed: module.onTap,
                icon: Icon(module.icon, size: 19),
                label: Text(
                  module.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.left,
                ),
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _RecordList extends StatefulWidget {
  const _RecordList({
    required this.records,
    required this.kinds,
    required this.repository,
    required this.onChanged,
  });
  final List<CorporateRecord> records;
  final List<CorporateRecordKind> kinds;
  final CorporateEnterpriseRepository repository;
  final VoidCallback onChanged;

  @override
  State<_RecordList> createState() => _RecordListState();
}

class _RecordListState extends State<_RecordList> {
  String _query = '';
  String _branch = '';
  String _status = '';

  @override
  Widget build(BuildContext context) {
    final source = widget.records
        .where((record) => widget.kinds.contains(record.kind))
        .toList();
    final branches = source.map((record) => record.branchId).toSet().toList()
      ..sort();
    final statuses = source.map((record) => record.status).toSet().toList()
      ..sort();
    final query = _query.trim().toLowerCase();
    final visible = source.where((record) {
      final text = '${record.title} ${record.subtitle} ${record.detail}'
          .toLowerCase();
      return (query.isEmpty || text.contains(query)) &&
          (_branch.isEmpty || record.branchId == _branch) &&
          (_status.isEmpty || record.status == _status);
    }).toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search records',
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _branch,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Branch'),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('All branches'),
                    ),
                    ...branches.map(
                      (value) =>
                          DropdownMenuItem(value: value, child: Text(value)),
                    ),
                  ],
                  onChanged: (value) => setState(() => _branch = value ?? ''),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _status,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('All statuses'),
                    ),
                    ...statuses.map(
                      (value) =>
                          DropdownMenuItem(value: value, child: Text(value)),
                    ),
                  ],
                  onChanged: (value) => setState(() => _status = value ?? ''),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? const Center(child: Text('No matching organization records.'))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: visible.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) => _RecordCard(
                    record: visible[index],
                    repository: widget.repository,
                    onChanged: widget.onChanged,
                  ),
                ),
        ),
      ],
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.record,
    required this.repository,
    required this.onChanged,
  });
  final CorporateRecord record;
  final CorporateEnterpriseRepository repository;
  final VoidCallback onChanged;

  IconData get _icon => switch (record.kind) {
    CorporateRecordKind.branch => Icons.account_tree_outlined,
    CorporateRecordKind.asset => Icons.precision_manufacturing_outlined,
    CorporateRecordKind.request => Icons.assignment_outlined,
    CorporateRecordKind.approval => Icons.rule_outlined,
    CorporateRecordKind.maintenance => Icons.event_repeat_outlined,
    CorporateRecordKind.contract => Icons.description_outlined,
    CorporateRecordKind.vendor => Icons.storefront_outlined,
    CorporateRecordKind.invoice => Icons.receipt_long_outlined,
    CorporateRecordKind.expense => Icons.payments_outlined,
    CorporateRecordKind.purchaseOrder => Icons.shopping_cart_outlined,
    CorporateRecordKind.teamMember => Icons.person_outline,
    CorporateRecordKind.report => Icons.insights_outlined,
    CorporateRecordKind.notification => Icons.notifications_outlined,
    CorporateRecordKind.review => Icons.verified_outlined,
  };

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    margin: EdgeInsets.zero,
    child: ListTile(
      isThreeLine: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      leading: CircleAvatar(
        backgroundColor: record.active
            ? AppColors.accentSurface
            : Colors.grey.shade200,
        child: Icon(
          _icon,
          color: record.active ? AppColors.brand : Colors.grey,
        ),
      ),
      title: Text(
        record.title,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${record.subtitle}\n${record.detail} · ${record.branchId}',
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (action) => _apply(context, action),
        itemBuilder: (context) => [
          if (record.kind == CorporateRecordKind.approval ||
              record.kind == CorporateRecordKind.request)
            const PopupMenuItem(value: 'approve', child: Text('Approve')),
          if (record.kind == CorporateRecordKind.request ||
              record.kind == CorporateRecordKind.maintenance)
            const PopupMenuItem(
              value: 'workflow_info',
              child: Text('Workflow sync status'),
            ),
          if (record.kind == CorporateRecordKind.invoice &&
              record.status != 'Paid')
            PopupMenuItem(
              value: 'payment',
              child: Text(
                record.status == 'Outstanding'
                    ? 'Initiate demo payment'
                    : 'Settle demo payment',
              ),
            ),
          if (record.kind == CorporateRecordKind.asset ||
              record.kind == CorporateRecordKind.branch ||
              record.kind == CorporateRecordKind.teamMember)
            const PopupMenuItem(
              value: 'toggle',
              child: Text('Archive / reactivate'),
            ),
          if (record.status == 'Completed')
            const PopupMenuItem(
              value: 'review',
              child: Text('Submit verified review'),
            ),
          const PopupMenuItem(value: 'detail', child: Text('Open detail')),
        ],
      ),
    ),
  );

  Future<void> _apply(BuildContext context, String action) async {
    try {
      switch (action) {
        case 'approve':
          await repository.approve(record.id, 'organizationAdmin');
        case 'workflow_info':
          if (context.mounted) {
            await showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Workflow sync unavailable'),
                content: const Text(
                  'Provider acceptance, workforce assignment, booking and completion require the backend. This local record will not skip those marketplace states.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
            );
          }
        case 'payment':
          await repository.recordDemoPayment(record.id, 'organizationAdmin');
        case 'toggle':
          await repository.toggleActive(record.id);
        case 'review':
          await repository.submitReview(
            record.id,
            'organizationAdmin',
            'Service completed as expected.',
          );
        case 'detail':
          if (context.mounted) await _detail(context);
      }
      if (action != 'detail') {
        onChanged();
      }
    } on Object catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }

  Future<void> _detail(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(record.title),
      content: Text(
        '${record.subtitle}\n\n${record.detail}\n\nStatus: ${record.status}\nHistory: ${record.history.join(' -> ')}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}
