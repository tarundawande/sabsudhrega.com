import 'package:sabsudhrega_frontend/core/theme/workspace_widgets.dart';
import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

import '../discovery_widgets.dart';
import '../booking_workspace.dart';
import '../marketplace_tracking.dart';
import '../professional_profile_screen.dart';
import '../request_service_screen.dart';
export '../professional_profile_screen.dart' show TechnicianProfileScreen;
export '../professional_portfolio_screens.dart' show WorkDetailScreen;
export '../customer_explore_screen.dart'
    show ServiceCategoryDetailScreen, TechnicianSearchResultsScreen;

import 'package:sabsudhrega_frontend/features/customer/data/customer_request_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/data/marketplace_store.dart';
import 'package:sabsudhrega_frontend/features/customer/data/saved_professionals_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/customer_discovery_models.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/customer_request_models.dart';
import 'package:sabsudhrega_frontend/features/customer/widgets/customer_empty_state.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class RequirementDetailScreen extends StatefulWidget {
  const RequirementDetailScreen({super.key, this.requirementId, this.title});

  final String? requirementId;
  final String? title;

  @override
  State<RequirementDetailScreen> createState() =>
      _RequirementDetailScreenState();
}

class _RequirementDetailScreenState extends State<RequirementDetailScreen> {
  final CustomerRequestRepository _repository =
      const DemoCustomerRequestRepository();
  ServiceRequest? _request;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = widget.requirementId == null
        ? null
        : await _repository.findById(widget.requirementId!);
    if (!mounted) return;
    setState(() {
      _request = r;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _repository.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final r = _request;
    if (r == null) {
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
            widget.title ?? l10n.requirementDetailsTitle,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        body: CustomerEmptyStateBody(
          icon: Icons.assignment_outlined,
          title: l10n.comingSoon,
          message: l10n.requirementDetailsHint,
        ),
      );
    }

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
          r.serviceName,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WorkspacePanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n.requestIdLabel}: ${r.id}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.assignedProfessionalLabel}: ${r.professionalName}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  Text(
                    r.professionalType,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Location: ${r.location}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  if (r.scheduledDate != null)
                    Text(
                      '${l10n.preferredDateLabel}: ${r.scheduledDate}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    r.summary,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.statusTimelineTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            ...r.timeline.map(
              (step) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(
                      step.done
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      size: 18,
                      color: step.done
                          ? AppColors.success
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        step.title,
                        style: TextStyle(
                          color: step.done
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                          fontWeight: step.done
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (step.timestamp != null)
                      Text(
                        step.timestamp!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (r.status != RequestStatus.completed &&
                r.status != RequestStatus.cancelled)
              OutlinedButton(
                onPressed: () async {
                  if (!await confirmDecision(
                    context,
                    l10n.cancelRequestButton,
                    marketText(
                      context,
                      'Cancel this local request?',
                      'यह स्थानीय अनुरोध रद्द करें?',
                    ),
                  )) {
                    return;
                  }
                  final updated = await _repository.updateStatus(
                    r.id,
                    RequestStatus.cancelled,
                  );
                  if (!context.mounted || updated == null) return;
                  setState(() => _request = updated);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.requestCancelledMessage)),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                ),
                child: Text(l10n.cancelRequestButton),
              ),
          ],
        ),
      ),
    );
  }
}

class SavedProfessionalsScreen extends StatefulWidget {
  const SavedProfessionalsScreen({super.key});

  @override
  State<SavedProfessionalsScreen> createState() =>
      _SavedProfessionalsScreenState();
}

class _SavedProfessionalsScreenState extends State<SavedProfessionalsScreen> {
  final SavedProfessionalsRepository _repository =
      const DemoSavedProfessionalsRepository();
  late Future<List<CustomerProfessional>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repository.loadSaved();
  }

  @override
  void dispose() {
    _repository.close();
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
          l10n.savedProfessionalsTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<List<CustomerProfessional>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return DiscoveryMessage(
              l10n.discoverLoadError,
              action: l10n.discoverRetry,
              onAction: () => setState(() {
                _future = _repository.loadSaved();
              }),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final saved = snapshot.data ?? const <CustomerProfessional>[];
          if (saved.isEmpty) {
            return CustomerEmptyState(
              icon: Icons.bookmark_border,
              title: l10n.emptyNoSavedProfessionalsTitle,
              message: l10n.noSavedProfessionalsHint2,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: saved.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final p = saved[index];
              return WorkspacePanel(
                child: InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          TechnicianProfileScreen(technicianId: p.id),
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.accentSurface,
                        child: Text(
                          p.name.substring(0, 1).toUpperCase(),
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
                              p.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              p.location ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          await _repository.remove(p.id);
                          if (!context.mounted) return;
                          setState(() {
                            _future = _repository.loadSaved();
                          });
                        },
                        child: Text(
                          l10n.removeSavedButton,
                          style: const TextStyle(color: Colors.red),
                        ),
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

class CustomerNotificationsScreen extends StatefulWidget {
  const CustomerNotificationsScreen({super.key});

  @override
  State<CustomerNotificationsScreen> createState() =>
      _CustomerNotificationsScreenState();
}

class _CustomerNotificationsScreenState
    extends State<CustomerNotificationsScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          l10n.notificationsTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: MarketRecords(
        builder: (c, store, rows) => rows.isEmpty
            ? const CustomerEmptyStateBody(
                icon: Icons.notifications_none,
                title: 'No notifications',
                message: 'Updates for your service jobs will appear here.',
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final row in rows.reversed)
                    WorkspacePanel(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          row.readCount < row.history.length
                              ? Icons.notifications_active
                              : Icons.notifications_none,
                          color: AppColors.brand,
                        ),
                        title: Text(row.input.title),
                        subtitle: Text(
                          row.history.isEmpty
                              ? stateText(c, row.state)
                              : stateText(
                                  c,
                                  MarketState.values.firstWhere(
                                    (state) =>
                                        state.name == row.history.last['code'],
                                    orElse: () => row.state,
                                  ),
                                ),
                        ),
                        onTap: () async {
                          if (store != null) await store.markRead(row);
                        },
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class PostRequirementScreen extends RequestServiceScreen {
  const PostRequirementScreen({super.key});
}

class CustomerEmptyStateBody extends StatelessWidget {
  const CustomerEmptyStateBody({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return CustomerEmptyState(icon: icon, title: title, message: message);
  }
}
