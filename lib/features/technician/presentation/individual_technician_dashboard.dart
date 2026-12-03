import 'package:sabsudhrega_frontend/features/customer/data/customer_chat_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/customer_chat_models.dart';
import 'package:sabsudhrega_frontend/features/customer/data/marketplace_store.dart';
import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:sabsudhrega_frontend/core/theme/workspace_widgets.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/demo_account.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/technician/data/technician_repository.dart';
import 'package:sabsudhrega_frontend/features/technician/domain/technician_models.dart';
import 'package:sabsudhrega_frontend/features/technician/presentation/screens/technician_inner_screens.dart';
import 'package:sabsudhrega_frontend/features/demo_data/presentation/demo_marketplace_metrics.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';
import 'package:sabsudhrega_frontend/features/customer/widgets/customer_empty_state.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/customer_chat_screen.dart';
import 'package:sabsudhrega_frontend/features/workforce/presentation/workforce_screens.dart';
import 'package:sabsudhrega_frontend/features/notifications/presentation/notification_center_screen.dart';

import '../domain/technician_marketplace_models.dart';
import '../data/technician_marketplace_repository.dart';
import '../data/technician_membership_repository.dart';
import 'technician_marketplace_screens.dart';
import 'technician_customer_analytics_screens.dart';

class IndividualTechnicianDashboard extends StatefulWidget {
  const IndividualTechnicianDashboard({super.key, this.account});

  final DemoAccount? account;

  @override
  State<IndividualTechnicianDashboard> createState() =>
      _IndividualTechnicianDashboardState();
}

class _IndividualTechnicianDashboardState
    extends State<IndividualTechnicianDashboard> {
  int _currentIndex = 0;
  final _messages = const DemoCustomerChatRepository().loadConversations();
  bool _isOnline = true;
  TechnicianMembership _membership = TechnicianMembership.free;

  final TechnicianRepository _repository = const DemoTechnicianRepository();
  late Future<TechnicianDashboardSnapshot> _dashboardFuture;
  late final _portfolio = _repository.loadPortfolio();

  @override
  void initState() {
    super.initState();
    _dashboardFuture = DemoTechnicianMarketplaceRepository(
      identity: TechnicianIdentity.forAccount(widget.account?.id),
    ).dashboard();
    _restoreOnline();
    _restoreMembership();
  }

  Future<void> _restoreMembership() async {
    final account = widget.account ?? await DemoSessionStore.load();
    final state = await const TechnicianMembershipRepository().load(
      account?.id ?? 'demo_technician',
    );
    if (mounted) {
      setState(
        () => _membership = state.active
            ? state.membership
            : TechnicianMembership.free,
      );
    }
  }

  Future<void> _restoreOnline() async {
    final account = widget.account ?? await DemoSessionStore.load();
    final preferences = await SharedPreferences.getInstance();
    final value = preferences.getBool(
      'technician_online:${account?.id ?? 'demo_technician'}',
    );
    if (mounted && value != null) setState(() => _isOnline = value);
  }

  Future<void> _setOnline(bool value) async {
    setState(() => _isOnline = value);
    final account = widget.account ?? await DemoSessionStore.load();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(
      'technician_online:${account?.id ?? 'demo_technician'}',
      value,
    );
  }

  @override
  void dispose() {
    _repository.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = widget.account?.displayName ?? l10n.technicianFallbackName;
    final identity = TechnicianIdentity.forAccount(widget.account?.id)
        .copyWith(membership: _membership);
    final pages = <Widget>[
      _TechnicianHomeTab(
        account: widget.account,
        name: name,
        isOnline: _isOnline,
        onToggleOnline: _setOnline,
        messages: _messages,
        portfolio: _portfolio,
        identity: identity,
        dashboardFuture: _dashboardFuture,
        onMarketplaceChanged: () {
          if (mounted) {
            setState(
              () => _dashboardFuture = DemoTechnicianMarketplaceRepository(
                identity: identity,
              ).dashboard(),
            );
          }
        },
      ),
      TechnicianLeadsScreen(identity: identity),
      TechnicianJobsLifecycleScreen(identity: identity),
      TechnicianChatInboxScreen(identity: identity),
      TechnicianProfileScreen(account: widget.account),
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
            icon: const Icon(Icons.person_outline),
            activeIcon: const Icon(Icons.person),
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}

class _TechnicianHomeTab extends StatelessWidget {
  const _TechnicianHomeTab({
    required this.account,
    required this.name,
    required this.isOnline,
    required this.onToggleOnline,
    required this.messages,
    required this.portfolio,
    required this.identity,
    required this.dashboardFuture,
    required this.onMarketplaceChanged,
  });

  final Future<List<ChatConversation>> messages;
  final Future<List<TechnicianPortfolioItem>> portfolio;
  final TechnicianIdentity identity;
  final DemoAccount? account;
  final String name;
  final bool isOnline;
  final ValueChanged<bool> onToggleOnline;
  final Future<TechnicianDashboardSnapshot> dashboardFuture;
  final VoidCallback onMarketplaceChanged;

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
                  radius: 24,
                  backgroundColor: AppColors.accentSurface,
                  child: Text(
                    name.trim().characters.firstOrNull?.toUpperCase() ?? '–',
                    style: const TextStyle(
                      color: AppColors.brand,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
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
                          NotificationCenterScreen(scopeId: identity.accountId),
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
            const DemoMarketplaceMetrics(role: 'technician'),
            const SizedBox(height: 20),
            FutureBuilder<TechnicianDashboardSnapshot>(
              future: dashboardFuture,
              builder: (context, snapshot) {
                final dashboard = snapshot.data;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    WorkspacePanel(
                      child: Row(
                        children: [
                          const Icon(Icons.location_on_outlined),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${identity.name} · ${dashboard?.primaryLocation ?? 'No primary location'}',
                            ),
                          ),
                          Chip(
                            label: Text(
                              identity.membership == TechnicianMembership.paid
                                  ? 'Paid demo'
                                  : 'Free',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    WorkspaceGrid(
                      children: [
                        WorkspaceMetric(
                          label: 'New leads',
                          value: '${dashboard?.leads.length ?? 0}',
                        ),
                        WorkspaceMetric(
                          label: 'Active jobs',
                          value: '${dashboard?.activeJobs ?? 0}',
                        ),
                        WorkspaceMetric(
                          label: 'Pending payments',
                          value: _formatPaise(dashboard?.pendingPayments ?? 0),
                        ),
                        WorkspaceMetric(
                          label: 'Reviews',
                          value: dashboard?.averageRating == null
                              ? 'No reviews'
                              : '${dashboard!.averageRating!.toStringAsFixed(1)} (${dashboard.reviews.length})',
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            _SectionTitle(text: l10n.recentActivityTitle),
            const SizedBox(height: 8),
            FutureBuilder<List<ChatConversation>>(
              future: messages,
              builder: (context, snapshot) => Column(
                children: [
                  for (final chat
                      in (snapshot.data ?? <ChatConversation>[]).where(
                        (c) => c.unreadCount > 0,
                      ))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: WorkspaceRow(
                        icon: Icons.mark_chat_unread_outlined,
                        title: chat.name,
                        subtitle: '${chat.lastMessage} · ${chat.time}',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ChatDetailScreen(conversation: chat),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            WorkspaceRow(
              icon: Icons.campaign_outlined,
              title: l10n.equipmentUpdates,
              subtitle: l10n.noEquipmentUpdates,
            ),
            const SizedBox(height: 20),
            const _SectionTitle(text: 'Marketplace leads'),
            const SizedBox(height: 8),
            FutureBuilder<TechnicianDashboardSnapshot>(
              future: dashboardFuture,
              builder: (context, snapshot) {
                final leads = snapshot.data?.leads ?? const <TechnicianLead>[];
                if (leads.isEmpty) {
                  return CustomerEmptyState(
                    icon: Icons.assignment_outlined,
                    title: l10n.emptyNoRequestsTitle,
                    message: l10n.emptyNoRequestsHint,
                  );
                }
                return Column(
                  children: leads
                      .map(
                        (lead) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _MarketplaceLeadCard(
                            lead: lead,
                            identity: identity,
                            onChanged: onMarketplaceChanged,
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
            const SizedBox(height: 20),
            WorkspaceRow(
              icon: Icons.person_outline,
              title: l10n.profileVisibility,
              subtitle: isOnline ? l10n.onlineStatus : l10n.offlineStatus,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TechnicianProfileScreen(account: account),
                ),
              ),
            ),
            const SizedBox(height: 20),
            _SectionTitle(text: l10n.technicianPortfolioTitle),
            const SizedBox(height: 8),
            FutureBuilder<List<TechnicianPortfolioItem>>(
              future: portfolio,
              builder: (context, snapshot) => Column(
                children: [
                  for (final post
                      in snapshot.data ?? <TechnicianPortfolioItem>[])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: WorkspaceRow(
                        icon: Icons.collections_bookmark_outlined,
                        title: post.title,
                        subtitle: '${post.category} · ${post.date}',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const TechnicianPortfolioScreen(),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            WorkspaceRow(
              icon: Icons.inventory_2_outlined,
              title: l10n.listedProducts,
              subtitle: l10n.noListedProducts,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _QuickLink(
                  label: l10n.technicianServicesTitle,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const TechnicianServicesScreen(),
                      ),
                    );
                  },
                ),
                _QuickLink(
                  label: l10n.technicianLocationsTitle,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const TechnicianLocationsScreen(),
                      ),
                    );
                  },
                ),
                _QuickLink(
                  label: l10n.technicianPortfolioTitle,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const TechnicianPortfolioScreen(),
                      ),
                    );
                  },
                ),
                _QuickLink(
                  label: l10n.workforceWorkOrdersTitle,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TechnicianWorkforceJobsScreen(
                        technicianId: TechnicianIdentity.forAccount(account?.id)
                            .employeeId,
                      ),
                    ),
                  ),
                ),
                _QuickLink(
                  label: 'Customers',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TechnicianCustomersScreen(
                        identity: TechnicianIdentity.forAccount(account?.id),
                      ),
                    ),
                  ),
                ),
                _QuickLink(
                  label: 'Analytics',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TechnicianAnalyticsScreen(
                        identity: TechnicianIdentity.forAccount(account?.id),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: Theme.of(context).textTheme.titleLarge);
  }
}

String _formatPaise(int paise) => '₹${(paise / 100).toStringAsFixed(0)}';

class _MarketplaceLeadCard extends StatelessWidget {
  const _MarketplaceLeadCard({
    required this.lead,
    required this.identity,
    required this.onChanged,
  });

  final TechnicianLead lead;
  final TechnicianIdentity identity;
  final VoidCallback onChanged;

  Future<void> _respond(BuildContext context, LeadAction action) async {
    try {
      await DemoTechnicianMarketplaceRepository(identity: identity)
          .respond(lead, action);
      onChanged();
    } on Object catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final input = lead.requirement.input;
    return WorkspacePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            input.title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text('${input.category} · ${input.subcategory} · ${input.area}'),
          const SizedBox(height: 4),
          Text(
            'Customer contact is protected until acceptance.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              FilledButton(
                onPressed: () => _respond(context, LeadAction.accept),
                child: const Text('Accept'),
              ),
              OutlinedButton(
                onPressed: () => _respond(context, LeadAction.decline),
                child: const Text('Decline'),
              ),
            ],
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
