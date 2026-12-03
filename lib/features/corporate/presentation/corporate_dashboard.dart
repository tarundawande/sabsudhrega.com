import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:sabsudhrega_frontend/core/theme/app_spacing.dart';
import 'package:sabsudhrega_frontend/core/theme/workspace_widgets.dart';
import 'package:sabsudhrega_frontend/core/widgets/profile_widgets.dart';
import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/demo_account.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_profile_store.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/auth/data/corporate_customer_registration_repository.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/demo_profile_editor.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/signup_view.dart';
import 'package:sabsudhrega_frontend/features/corporate/data/corporate_repository.dart';
import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_models.dart';
import 'package:sabsudhrega_frontend/features/corporate/presentation/screens/corporate_inner_screens.dart';
import 'package:sabsudhrega_frontend/features/corporate/presentation/screens/corporate_operations_screens.dart';
import 'package:sabsudhrega_frontend/features/corporate/presentation/corporate_enterprise_screen.dart';
import 'package:sabsudhrega_frontend/features/demo_data/presentation/demo_marketplace_metrics.dart';
import 'package:sabsudhrega_frontend/features/operations/presentation/operations_module_screens.dart';
import 'package:sabsudhrega_frontend/features/customer/widgets/customer_empty_state.dart';
import 'package:sabsudhrega_frontend/features/language/presentation/language_selector_screen.dart';
import 'package:sabsudhrega_frontend/features/legal/presentation/legal_hub_screen.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';
import 'package:sabsudhrega_frontend/features/notifications/presentation/notification_center_screen.dart';
import 'package:sabsudhrega_frontend/features/corporate/presentation/corporate_communication_screen.dart';

// The legacy private home remains for compatibility with historical layouts;
// the dashboard now uses CorporateEnterpriseScreen as its primary surface.
// ignore_for_file: unused_element, unused_field

class CorporateCustomerDashboard extends StatefulWidget {
  const CorporateCustomerDashboard({super.key, this.account});

  final DemoAccount? account;

  @override
  State<CorporateCustomerDashboard> createState() =>
      _CorporateCustomerDashboardState();
}

class _CorporateCustomerDashboardState
    extends State<CorporateCustomerDashboard> {
  int _currentIndex = 0;

  late final CorporateRepository _repository;
  late Future<List<AmcContract>> _contractsFuture;
  late Future<List<CorporateEquipment>> _equipmentFuture;
  late Future<List<CorporateTicket>> _ticketsFuture;
  CorporateCustomerRegistrationRecord? _registration;

  @override
  void initState() {
    super.initState();
    _repository = DemoCorporateRepository(organizationId: _organizationId);
    _contractsFuture = _repository.loadContracts();
    _equipmentFuture = _repository.loadEquipment();
    _ticketsFuture = _repository.loadTickets();
    _loadRegistration();
  }

  Future<void> _loadRegistration() async {
    final registration = await const CorporateCustomerRegistrationRepository()
        .byAccount(_organizationId);
    if (mounted) setState(() => _registration = registration);
  }

  String get _organizationId => widget.account?.id ?? 'demo_corporate';

  @override
  void dispose() {
    _repository.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pages = <Widget>[
      CorporateEnterpriseScreen(
        organizationId: _organizationId,
        organizationName:
            _registration?.data.company.displayName.isNotEmpty == true
            ? _registration!.data.company.displayName
            : _registration?.data.company.registeredName ?? 'Demo Corporate',
        onInvitations: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                CorporateInvitationsScreen(organizationId: _organizationId),
          ),
        ),
        onNotifications: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => NotificationCenterScreen(scopeId: _organizationId),
          ),
        ),
        onContracts: () => setState(() => _currentIndex = 1),
        onProfile: () => setState(() => _currentIndex = 4),
      ),
      CorporateContractsScreen(organizationId: _organizationId),
      CorporateTicketsScreen(organizationId: _organizationId),
      CorporateCommunicationScreen(organizationId: _organizationId),
      CorporateProfileScreen(
        account: widget.account,
        registration: _registration,
      ),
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
            icon: const Icon(Icons.description_outlined),
            activeIcon: const Icon(Icons.description),
            label: l10n.navContracts,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.confirmation_number_outlined),
            activeIcon: const Icon(Icons.confirmation_number),
            label: l10n.navTickets,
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

class CorporateDashboard extends CorporateCustomerDashboard {
  const CorporateDashboard({super.key, super.account});
}

class _CorporateHomeTab extends StatelessWidget {
  const _CorporateHomeTab({
    required this.name,
    required this.contractsFuture,
    required this.equipmentFuture,
    required this.ticketsFuture,
  });

  final String name;
  final Future<List<AmcContract>> contractsFuture;
  final Future<List<CorporateEquipment>> equipmentFuture;
  final Future<List<CorporateTicket>> ticketsFuture;

  String get _organizationId => 'demo_corporate';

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
                      const Text(
                        'Demo Manufacturing Ltd.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          NotificationCenterScreen(scopeId: _organizationId),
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
            const DemoMarketplaceMetrics(role: 'corporate'),
            const SizedBox(height: 20),
            FutureBuilder<List<AmcContract>>(
              future: contractsFuture,
              builder: (context, cSnap) {
                final contracts = cSnap.data ?? const <AmcContract>[];
                final active = contracts
                    .where((c) => c.status == 'Active')
                    .length;
                return FutureBuilder<List<CorporateTicket>>(
                  future: ticketsFuture,
                  builder: (context, tSnap) {
                    final tickets = tSnap.data ?? const <CorporateTicket>[];
                    final open = tickets
                        .where((t) => t.status == 'Open')
                        .length;
                    final completed = tickets
                        .where((t) => t.status == 'Completed')
                        .length;
                    return WorkspaceGrid(
                      children: [
                        WorkspaceMetric(
                          label: l10n.activeAmcLabel,
                          value: '$active',
                        ),
                        WorkspaceMetric(
                          label: l10n.upcomingExpiryLabel,
                          value: '1',
                        ),
                        WorkspaceMetric(
                          label: l10n.openTicketsLabel,
                          value: '$open',
                        ),
                        WorkspaceMetric(
                          label: l10n.completedServicesLabel,
                          value: '$completed',
                        ),
                      ],
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CorporateOneTimeServiceScreen(
                    organizationId: _organizationId,
                    provider: const CorporateProvider(
                      id: 'CP-1',
                      name: 'CoolCare Services Pvt. Ltd.',
                      verified: true,
                      contractSummary: 'Pune coverage and annual maintenance',
                    ),
                  ),
                ),
              ),
              icon: const Icon(Icons.add),
              label: Text(l10n.raiseServiceRequestButton),
            ),
            const SizedBox(height: 12),
            WorkspaceRow(
              icon: Icons.event_available_outlined,
              title: l10n.maintenanceSchedule,
              subtitle: l10n.noScheduledMaintenance,
            ),
            const SizedBox(height: 20),
            Text(
              l10n.amcContractsTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            FutureBuilder<List<AmcContract>>(
              future: contractsFuture,
              builder: (context, snapshot) {
                final contracts = snapshot.data ?? const <AmcContract>[];
                if (contracts.isEmpty) {
                  return CustomerEmptyState(
                    icon: Icons.description_outlined,
                    title: l10n.emptyNoRequestsTitle,
                    message: l10n.emptyNoRequestsHint,
                  );
                }
                return Column(
                  children: contracts
                      .map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _ContractCard(contract: c),
                        ),
                      )
                      .toList(),
                );
              },
            ),
            const SizedBox(height: 20),
            Text(
              l10n.equipmentTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            FutureBuilder<List<CorporateEquipment>>(
              future: equipmentFuture,
              builder: (context, snapshot) {
                final equipment = snapshot.data ?? const <CorporateEquipment>[];
                if (equipment.isEmpty) {
                  return CustomerEmptyState(
                    icon: Icons.precision_manufacturing_outlined,
                    title: l10n.emptyNoRequestsTitle,
                    message: l10n.emptyNoRequestsHint,
                  );
                }
                return Column(
                  children: equipment
                      .map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _EquipmentCard(equipment: e),
                        ),
                      )
                      .toList(),
                );
              },
            ),
            const SizedBox(height: 20),
            Text(
              l10n.serviceRequestsTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            FutureBuilder<List<CorporateTicket>>(
              future: ticketsFuture,
              builder: (context, snapshot) {
                final tickets = snapshot.data ?? const <CorporateTicket>[];
                if (tickets.isEmpty) {
                  return CustomerEmptyState(
                    icon: Icons.confirmation_number_outlined,
                    title: l10n.emptyNoRequestsTitle,
                    message: l10n.emptyNoRequestsHint,
                  );
                }
                return Column(
                  children: tickets
                      .map(
                        (t) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _TicketCard(ticket: t),
                        ),
                      )
                      .toList(),
                );
              },
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _QuickLink(
                  label: l10n.branchesTitle,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CorporateBranchesScreen(),
                    ),
                  ),
                ),
                _QuickLink(
                  label: l10n.viewAmcButton,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CorporateContractsScreen(
                          organizationId: _organizationId,
                        ),
                      ),
                    );
                  },
                ),
                _QuickLink(
                  label: l10n.myEquipmentButton,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CorporateEquipmentScreen(
                          organizationId: _organizationId,
                        ),
                      ),
                    );
                  },
                ),
                _QuickLink(
                  label: l10n.serviceHistoryButton,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CorporateServiceHistoryScreen(
                          organizationId: _organizationId,
                        ),
                      ),
                    );
                  },
                ),
                _QuickLink(
                  label: l10n.viewInvoicesButton,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CorporateBillingScreen(
                          organizationId: _organizationId,
                        ),
                      ),
                    );
                  },
                ),
                _QuickLink(
                  label: l10n.maintenanceProvidersTitle,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CorporateProvidersScreen(
                          organizationId: _organizationId,
                        ),
                      ),
                    );
                  },
                ),
                _QuickLink(
                  label: l10n.myAmcEnquiriesTitle,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CorporateMyAmcEnquiriesScreen(
                        organizationId: _organizationId,
                      ),
                    ),
                  ),
                ),
                _QuickLink(
                  label: l10n.myServiceRequestsTitle,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CorporateMyServiceRequestsScreen(
                        organizationId: _organizationId,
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

class _ContractCard extends StatelessWidget {
  const _ContractCard({required this.contract});

  final AmcContract contract;

  @override
  Widget build(BuildContext context) {
    return WorkspaceRow(
      icon: Icons.description_outlined,
      title: contract.provider,
      subtitle:
          '${contract.type} · ${contract.status}\n${contract.id} · ${contract.startDate} – ${contract.endDate}',
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CorporateContractDetailScreen(contract: contract),
        ),
      ),
    );
  }
}

class _EquipmentCard extends StatelessWidget {
  const _EquipmentCard({required this.equipment});

  final CorporateEquipment equipment;

  @override
  Widget build(BuildContext context) {
    return WorkspacePanel(
      child: Row(
        children: [
          const Icon(
            Icons.precision_manufacturing_outlined,
            color: AppColors.brand,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  equipment.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${equipment.brand} ${equipment.model}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  '${equipment.location} • ${equipment.coverage}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket});

  final CorporateTicket ticket;

  @override
  Widget build(BuildContext context) {
    return WorkspacePanel(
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
          const SizedBox(height: 2),
          Text(
            '${ticket.id} • ${ticket.equipment}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            '${ticket.provider} • ${ticket.createdDate}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            ticket.status,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.brand,
            ),
          ),
        ],
      ),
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

class CorporateProfileScreen extends StatefulWidget {
  const CorporateProfileScreen({super.key, this.account, this.registration});

  final DemoAccount? account;
  final CorporateCustomerRegistrationRecord? registration;

  @override
  State<CorporateProfileScreen> createState() => _CorporateProfileScreenState();
}

class _CorporateProfileScreenState extends State<CorporateProfileScreen> {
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
    final name = account?.displayName ?? l10n.corporateFallbackName;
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
          l10n.corporateProfileTitle,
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
            icon: Icons.apartment_outlined,
            trailing: VerificationBadge(
              label: l10n.profileVerificationPending,
              pending: true,
            ),
          ),
          if (widget.registration != null) ...[
            const SizedBox(height: AppSpacing.md),
            WorkspacePanel(
              child: Text(
                '${widget.registration!.data.company.registeredName}\n'
                '${widget.registration!.data.company.industry.isEmpty ? 'Corporate organization' : widget.registration!.data.company.industry} · '
                '${widget.registration!.data.branches.length} branch${widget.registration!.data.branches.length == 1 ? '' : 'es'}',
                style: const TextStyle(color: AppColors.textPrimary),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          ProfileSection(
            title: l10n.profileOrganizationSection,
            children: [
              ProfileOptionTile(
                icon: Icons.edit_outlined,
                title: l10n.editProfileButton2,
                onTap: () => _editProfile(context),
              ),
              ProfileOptionTile(
                icon: Icons.apartment_outlined,
                title: l10n.organizationDetailsTitle,
                onTap: () => _editProfile(context),
              ),
              ProfileOptionTile(
                icon: Icons.person_outline,
                title: l10n.authorizedContactTitle,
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
                icon: Icons.account_tree_outlined,
                title: l10n.branchesTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CorporateBranchesScreen(),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.groups_outlined,
                title: l10n.employeeManagementTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const EmployeeManagementScreen(),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.admin_panel_settings_outlined,
                title: l10n.rolesPermissionsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const RolesPermissionsScreen(),
                  ),
                ),
              ),
            ],
          ),
          ProfileSection(
            title: l10n.profileBusinessSection,
            children: [
              ProfileOptionTile(
                icon: Icons.description_outlined,
                title: l10n.contractsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AmcContractsScreen(role: 'corporate'),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.confirmation_number_outlined,
                title: l10n.serviceRequestsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CorporateTicketsScreen(
                      organizationId: account?.id ?? 'demo_corporate',
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.precision_manufacturing_outlined,
                title: l10n.equipmentTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CorporateEquipmentScreen(
                      organizationId: account?.id ?? 'demo_corporate',
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.history,
                title: l10n.serviceHistoryTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CorporateServiceHistoryScreen(
                      organizationId: account?.id ?? 'demo_corporate',
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.assignment_turned_in_outlined,
                title: l10n.workReportsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CorporateWorkReportsScreen(),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.check_circle_outline,
                title: l10n.receiptsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CorporateReceiptsScreen(),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.folder_outlined,
                title: l10n.documentsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CorporateDocumentsScreen(),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.receipt_long_outlined,
                title: l10n.billingInformationTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CorporateBillingScreen(
                      organizationId: account?.id ?? 'demo_corporate',
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.payments_outlined,
                title: l10n.invoicesPaymentsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const InvoicesScreen(role: 'corporate'),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.engineering_outlined,
                title: l10n.maintenanceProvidersTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CorporateProvidersScreen(
                      organizationId: account?.id ?? 'demo_corporate',
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.mail_outline,
                title: l10n.invitationsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CorporateInvitationsScreen(
                      organizationId: account?.id ?? 'demo_corporate',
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
                icon: Icons.notifications_outlined,
                title: l10n.notificationPreferencesTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => NotificationCenterScreen(
                      scopeId: account?.id ?? 'demo_corporate',
                    ),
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
                icon: Icons.security_outlined,
                title: l10n.securitySettingsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const SecuritySettingsScreen(),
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
                title: l10n.helpSupportTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const LegalSupportHubScreen(),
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
