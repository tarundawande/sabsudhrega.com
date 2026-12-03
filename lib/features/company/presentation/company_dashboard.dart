import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:sabsudhrega_frontend/core/theme/app_spacing.dart';
import 'package:sabsudhrega_frontend/core/theme/workspace_widgets.dart';
import 'package:sabsudhrega_frontend/core/widgets/profile_widgets.dart';
import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/demo_account.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_profile_store.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/demo_profile_editor.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/signup_view.dart';
import 'package:sabsudhrega_frontend/features/language/presentation/language_selector_screen.dart';
import 'package:sabsudhrega_frontend/features/legal/presentation/legal_hub_screen.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/customer_chat_screen.dart';
import 'package:sabsudhrega_frontend/features/customer/widgets/customer_empty_state.dart';
import 'package:sabsudhrega_frontend/features/operations/presentation/operations_module_screens.dart';
import 'package:sabsudhrega_frontend/features/workforce/presentation/workforce_screens.dart';
import 'package:sabsudhrega_frontend/features/workforce/data/workforce_repository.dart';
import 'package:sabsudhrega_frontend/features/workforce/domain/workforce_models.dart';
import 'package:sabsudhrega_frontend/features/company/data/company_workspace_repository.dart';
import 'package:sabsudhrega_frontend/features/company/domain/company_workspace_models.dart';
import 'package:sabsudhrega_frontend/features/company/presentation/company_workspace_screen.dart';
import 'package:sabsudhrega_frontend/features/company/presentation/company_marketplace_screen.dart';
import 'package:sabsudhrega_frontend/features/company/presentation/company_portfolio_screen.dart';
import 'package:sabsudhrega_frontend/features/company/presentation/company_support_screen.dart';
import 'package:sabsudhrega_frontend/features/company/presentation/company_settings_screen.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';
import 'package:sabsudhrega_frontend/features/notifications/presentation/notification_center_screen.dart';

class ServiceProviderCompanyDashboard extends StatefulWidget {
  const ServiceProviderCompanyDashboard({super.key, this.account});

  final DemoAccount? account;

  @override
  State<ServiceProviderCompanyDashboard> createState() =>
      _ServiceProviderCompanyDashboardState();
}

class _ServiceProviderCompanyDashboardState
    extends State<ServiceProviderCompanyDashboard> {
  int _currentIndex = 0;
  bool _isOnline = true;

  late final CompanyWorkspaceRepository _workspaceRepository;
  late final WorkforceRepository _workforceRepository;
  late Future<CompanyWorkspaceSnapshot> _workspaceFuture;
  late Future<WorkforceSnapshot> _workforceFuture;

  @override
  void initState() {
    super.initState();
    final companyId = widget.account?.id ?? 'demo_business';
    _workspaceRepository = CompanyWorkspaceRepository(companyId: companyId);
    _workforceRepository = WorkforceRepository(companyId: companyId);
    _workspaceFuture = _workspaceRepository.load();
    _workforceFuture = _workforceRepository.load();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = widget.account?.displayName ?? l10n.companyFallbackName;
    final pages = <Widget>[
      _CompanyHomeTab(
        name: name,
        companyId: widget.account?.id ?? 'demo_business',
        isOnline: _isOnline,
        onToggleOnline: (v) => setState(() => _isOnline = v),
        workspaceFuture: _workspaceFuture,
        workforceFuture: _workforceFuture,
      ),
      CompanyMarketplaceScreen(
        accountId: widget.account?.id ?? 'demo_business',
      ),
      CompanyWorkforceScreen(companyId: widget.account?.id ?? 'demo_business'),
      const CustomerChatScreen(),
      CompanyProfileScreen(account: widget.account),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard_outlined),
            activeIcon: const Icon(Icons.dashboard),
            label: l10n.navHome,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.assignment_outlined),
            activeIcon: const Icon(Icons.assignment),
            label: l10n.navWork,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.work_outline),
            activeIcon: const Icon(Icons.work),
            label: l10n.navJobs,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.chat_bubble_outline),
            activeIcon: const Icon(Icons.chat_bubble),
            label: l10n.navChat,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.business_outlined),
            activeIcon: const Icon(Icons.business),
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}

// Alias for compatibility
class CompanyDashboard extends ServiceProviderCompanyDashboard {
  const CompanyDashboard({super.key, super.account});
}

class _CompanyHomeTab extends StatelessWidget {
  const _CompanyHomeTab({
    required this.name,
    required this.companyId,
    required this.isOnline,
    required this.onToggleOnline,
    required this.workspaceFuture,
    required this.workforceFuture,
  });

  final String name;
  final String companyId;
  final bool isOnline;
  final ValueChanged<bool> onToggleOnline;
  final Future<CompanyWorkspaceSnapshot> workspaceFuture;
  final Future<WorkforceSnapshot> workforceFuture;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.accentSurface,
                  child: const Icon(Icons.business, color: AppColors.brand),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        isOnline ? l10n.onlineStatus : l10n.offlineStatus,
                        style: TextStyle(
                          fontSize: 12,
                          color: isOnline
                              ? AppColors.success
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(value: isOnline, onChanged: onToggleOnline),
                IconButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          NotificationCenterScreen(scopeId: companyId),
                    ),
                  ),
                  icon: const Icon(
                    Icons.notifications_none,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            FutureBuilder<CompanyWorkspaceSnapshot>(
              future: workspaceFuture,
              builder: (context, workspaceSnap) {
                final items =
                    workspaceSnap.data?.items ?? const <CompanyWorkspaceItem>[];
                final leads = items
                    .where((item) => item.kind == CompanyWorkspaceKind.lead)
                    .toList();
                return FutureBuilder<WorkforceSnapshot>(
                  future: workforceFuture,
                  builder: (context, workforceSnap) {
                    final jobs =
                        workforceSnap.data?.jobs ?? const <WorkforceJob>[];
                    return WorkspaceGrid(
                      children: [
                        WorkspaceMetric(
                          label: l10n.activeJobsLabel2,
                          value:
                              '${jobs.where((job) => job.status != WorkforceJobStatus.closed && job.status != WorkforceJobStatus.cancelled).length}',
                        ),
                        WorkspaceMetric(
                          label: l10n.newRequirementsLabel2,
                          value:
                              '${leads.where((lead) => lead.status == 'New').length}',
                        ),
                        WorkspaceMetric(
                          label: l10n.pendingRequestsLabel2,
                          value:
                              '${leads.where((lead) => lead.status != 'Completed').length}',
                        ),
                        WorkspaceMetric(
                          label: l10n.completedJobsLabel2,
                          value:
                              '${jobs.where((job) => job.status == WorkforceJobStatus.closed || job.status == WorkforceJobStatus.completed).length}',
                        ),
                      ],
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 20),
            Text(
              l10n.companyTeamTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            FutureBuilder<WorkforceSnapshot>(
              future: workforceFuture,
              builder: (context, snapshot) {
                final workforce = snapshot.data;
                final employees =
                    workforce?.employees ?? const <WorkforceEmployee>[];
                final jobs = workforce?.jobs ?? const <WorkforceJob>[];
                return WorkspacePanel(
                  child: Row(
                    children: [
                      _TeamStat(
                        label: l10n.teamSizeLabel,
                        value: '${employees.length}',
                      ),
                      _TeamStat(
                        label: l10n.activeTechniciansLabel,
                        value:
                            '${employees.where((employee) => employee.active).length}',
                      ),
                      _TeamStat(
                        label: l10n.assignedWorkLabel,
                        value:
                            '${jobs.where((job) => job.assignedTechnicianIds.isNotEmpty && job.status != WorkforceJobStatus.closed && job.status != WorkforceJobStatus.cancelled).length}',
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            Text(
              l10n.businessRequestsTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            FutureBuilder<CompanyWorkspaceSnapshot>(
              future: workspaceFuture,
              builder: (context, snapshot) {
                final list =
                    (snapshot.data?.items ?? const <CompanyWorkspaceItem>[])
                        .where((item) => item.kind == CompanyWorkspaceKind.lead)
                        .toList();
                if (list.isEmpty) {
                  return CustomerEmptyState(
                    icon: Icons.assignment_outlined,
                    title: l10n.emptyNoRequestsTitle,
                    message: l10n.emptyNoRequestsHint,
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: list
                      .map(
                        (r) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  r.subtitle,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  '${r.branch} • ${r.status}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
            const SizedBox(height: 20),
            Text(
              l10n.branchesTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            FutureBuilder<CompanyWorkspaceSnapshot>(
              future: workspaceFuture,
              builder: (context, snapshot) => Column(
                children: [
                  for (final site
                      in (snapshot.data?.items ??
                              const <CompanyWorkspaceItem>[])
                          .where(
                            (item) => item.kind == CompanyWorkspaceKind.branch,
                          ))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: WorkspaceRow(
                        icon: Icons.location_on_outlined,
                        title: site.title,
                        subtitle: '${site.subtitle} · ${site.branch}',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CompanyWorkspaceScreen(
                              companyId: companyId,
                              initialTab: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.recentActivityTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            _ActivityTile(text: 'New requirement received'),
            _ActivityTile(text: 'Technician assigned to job'),
            _ActivityTile(text: 'Job completed'),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _QuickLink(
                  label: l10n.manageServicesButton,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CompanyWorkspaceScreen(
                        companyId: companyId,
                        initialTab: 1,
                      ),
                    ),
                  ),
                ),
                _QuickLink(
                  label: l10n.manageLocationsButton,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CompanyWorkspaceScreen(
                        companyId: companyId,
                        initialTab: 1,
                      ),
                    ),
                  ),
                ),
                _QuickLink(
                  label: l10n.addWorkButton2,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CompanyWorkspaceScreen(
                        companyId: companyId,
                        initialTab: 1,
                      ),
                    ),
                  ),
                ),
                _QuickLink(
                  label: l10n.viewRequirementsButton,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          CompanyMarketplaceScreen(accountId: companyId),
                    ),
                  ),
                ),
                _QuickLink(
                  label: l10n.manageTeamButton,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          CompanyWorkforceScreen(companyId: companyId),
                    ),
                  ),
                ),
                _QuickLink(
                  label: 'CRM and leads',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          CompanyWorkspaceScreen(companyId: companyId),
                    ),
                  ),
                ),
                _QuickLink(
                  label: 'Finance and AMC',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CompanyWorkspaceScreen(
                        companyId: companyId,
                        initialTab: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamStat extends StatelessWidget {
  const _TeamStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.brand,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.history_outlined),
      title: Text(text),
    );
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.brand,
        side: const BorderSide(color: AppColors.brand),
      ),
      child: Text(label),
    );
  }
}

class CompanyProfileScreen extends StatefulWidget {
  const CompanyProfileScreen({super.key, this.account});

  final DemoAccount? account;

  @override
  State<CompanyProfileScreen> createState() => _CompanyProfileScreenState();
}

class _CompanyProfileScreenState extends State<CompanyProfileScreen> {
  DemoAccount? _account;

  DemoAccount? get account => _account ?? widget.account;

  @override
  void initState() {
    super.initState();
    _restoreProfile();
  }

  Future<void> _restoreProfile() async {
    final original = widget.account;
    if (original == null) return;
    final restored = await DemoProfileStore.load(original);
    if (mounted) setState(() => _account = restored);
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .toList();
    if (parts.isEmpty) return '';
    return parts.map((p) => p[0].toUpperCase()).join();
  }

  Future<void> _editProfile(BuildContext context) async {
    final current = account;
    if (current == null) return;
    final updated = await Navigator.of(context).push<DemoAccount>(
      MaterialPageRoute(builder: (_) => DemoProfileEditor(account: current)),
    );
    if (updated != null && mounted) setState(() => _account = updated);
  }

  void _openBackendFeature(BuildContext context, String title, IconData icon) {
    final l10n = AppLocalizations.of(context)!;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BackendDependencyScreen(
          title: title,
          message: l10n.backendDependencyMessage,
          icon: icon,
        ),
      ),
    );
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showProfileConfirmationDialog(
      context: context,
      title: l10n.deleteAccountConfirmTitle,
      message: l10n.deleteAccountConfirmMessage,
      cancelLabel: l10n.cancelButton,
      confirmLabel: l10n.confirmButton,
    );
    if (confirmed && context.mounted) {
      _openBackendFeature(
        context,
        l10n.deleteAccountTitle,
        Icons.delete_outline,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = account?.displayName ?? l10n.companyFallbackName;
    final contact = [
      account?.email,
      account?.mobileNumber,
    ].whereType<String>().where((value) => value.isNotEmpty).join(' · ');
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          l10n.companyProfileTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xl,
        ),
        children: [
          ProfileHeader(
            initials: _initials(name),
            title: name,
            subtitle: contact,
            icon: Icons.business_outlined,
            trailing: VerificationBadge(
              label: l10n.profileVerificationPending,
              pending: true,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ProfileSection(
            title: l10n.profileBusinessSection,
            children: [
              ProfileOptionTile(
                icon: Icons.edit_outlined,
                title: l10n.editProfileButton2,
                onTap: () => _editProfile(context),
              ),
              ProfileOptionTile(
                icon: Icons.business_center_outlined,
                title: l10n.businessDetailsTitle,
                onTap: () => _editProfile(context),
              ),
              ProfileOptionTile(
                icon: Icons.contact_phone_outlined,
                title: l10n.contactInformationTitle,
                onTap: () => _editProfile(context),
              ),
              ProfileOptionTile(
                icon: Icons.location_on_outlined,
                title: l10n.registeredAddressTitle,
                onTap: () => _editProfile(context),
              ),
              ProfileOptionTile(
                icon: Icons.badge_outlined,
                title: l10n.registrationDetailsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const GstSettingsScreen()),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.assignment_outlined,
                title: l10n.viewRequirementsButton,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CompanyMarketplaceScreen(
                      accountId: account?.id ?? 'demo_business',
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.work_outline,
                title: l10n.companyJobsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CompanyWorkforceScreen(
                      companyId: account?.id ?? 'demo_business',
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.description_outlined,
                title: l10n.contractsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AmcContractsScreen(role: 'company'),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.miscellaneous_services_outlined,
                title: l10n.companyServicesTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CompanyWorkspaceScreen(
                      companyId: account?.id ?? 'demo_business',
                      initialTab: 1,
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.location_on_outlined,
                title: l10n.companyLocationsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CompanyWorkspaceScreen(
                      companyId: account?.id ?? 'demo_business',
                      initialTab: 1,
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.collections_bookmark_outlined,
                title: l10n.companyPortfolioTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CompanyPortfolioScreen(
                      companyId: account?.id ?? 'demo_business',
                    ),
                  ),
                ),
              ),
            ],
          ),
          ProfileSection(
            title: l10n.profilePreferencesSection,
            children: [
              ProfileOptionTile(
                icon: Icons.account_tree_outlined,
                title: l10n.branchManagementTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CompanyWorkspaceScreen(
                      companyId: account?.id ?? 'demo_business',
                      initialTab: 1,
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.groups_outlined,
                title: l10n.teamMembersTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CompanyWorkforceScreen(
                      companyId: account?.id ?? 'demo_business',
                      initialTab: 1,
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.manage_accounts_outlined,
                title: l10n.companyWorkforceTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CompanyWorkforceScreen(
                      companyId: account?.id ?? 'demo_business',
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.category_outlined,
                title: l10n.serviceCategoriesTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CompanyWorkspaceScreen(
                      companyId: account?.id ?? 'demo_business',
                      initialTab: 1,
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.map_outlined,
                title: l10n.operatingLocationsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CompanyWorkspaceScreen(
                      companyId: account?.id ?? 'demo_business',
                      initialTab: 1,
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.folder_outlined,
                title: l10n.businessDocumentsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const DocumentsScreen(role: 'company'),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.payments_outlined,
                title: l10n.paymentBillingTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PaymentsScreen(role: 'company'),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.language,
                title: l10n.languageTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const LanguageSelectorScreen(),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.tune_outlined,
                title: l10n.companySettingsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CompanySettingsScreen(
                      companyId: account?.id ?? 'demo_business',
                    ),
                  ),
                ),
              ),
            ],
          ),
          ProfileSection(
            title: l10n.profileSupportSection,
            children: [
              ProfileOptionTile(
                icon: Icons.help_outline,
                title: l10n.companySupportComplaints,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CompanySupportScreen(
                      companyId: account?.id ?? 'demo_business',
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.security_outlined,
                title: l10n.privacySecurityTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const SecuritySettingsScreen(),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.gavel,
                title: l10n.legalSupportTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const LegalSupportHubScreen(),
                  ),
                ),
              ),
            ],
          ),
          ProfileSection(
            title: l10n.profileSecuritySection,
            children: [
              ProfileOptionTile(
                icon: Icons.delete_outline,
                title: l10n.deleteAccountTitle,
                destructive: true,
                onTap: () => _deleteAccount(context),
              ),
              ProfileOptionTile(
                icon: Icons.logout,
                title: l10n.logoutButton,
                onTap: () async {
                  await DemoSessionStore.clear();
                  if (!context.mounted) return;
                  await Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const SignupView()),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CompanyManagementScreen extends StatelessWidget {
  const CompanyManagementScreen({
    super.key,
    required this.title,
    required this.entries,
    this.companyId = 'demo_business',
  });

  final String title;
  final List<String> entries;
  final String companyId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isTeam = title.toLowerCase().contains('team');
    void openScopedFlow() => Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => isTeam
            ? CompanyWorkforceScreen(companyId: companyId, initialTab: 1)
            : CompanyWorkspaceScreen(companyId: companyId, initialTab: 1),
      ),
    );
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) => WorkspacePanel(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Icons.check_circle_outline,
              color: AppColors.success,
            ),
            title: Text(entries[index]),
            trailing: IconButton(
              tooltip: l10n.editButton,
              onPressed: openScopedFlow,
              icon: const Icon(Icons.edit_outlined),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openScopedFlow,
        icon: const Icon(Icons.add),
        label: Text(l10n.addButton),
      ),
    );
  }
}
