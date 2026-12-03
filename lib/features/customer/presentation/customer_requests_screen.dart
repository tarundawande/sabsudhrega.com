import 'package:sabsudhrega_frontend/core/theme/workspace_widgets.dart';
import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

import '../data/marketplace_store.dart';
import 'marketplace_tracking.dart';
import 'service_review_screen.dart';
import 'request_service_screen.dart';

import 'package:sabsudhrega_frontend/features/customer/data/customer_request_repository.dart';
import 'package:sabsudhrega_frontend/features/customer/domain/customer_request_models.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/screens/customer_screen_shells.dart';
import 'package:sabsudhrega_frontend/features/customer/widgets/customer_empty_state.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class CustomerRequestsScreen extends StatefulWidget {
  const CustomerRequestsScreen({super.key});

  @override
  State<CustomerRequestsScreen> createState() => _CustomerRequestsScreenState();
}

class _CustomerRequestsScreenState extends State<CustomerRequestsScreen> {
  final CustomerRequestRepository _repository =
      const DemoCustomerRequestRepository();
  late Future<List<ServiceRequest>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repository.loadRequests();
    DemoCustomerRequestRepository.changes.addListener(_refresh);
  }

  void _refresh() => setState(() => _future = _repository.loadRequests());

  @override
  void dispose() {
    DemoCustomerRequestRepository.changes.removeListener(_refresh);
    _repository.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          actions: [
            IconButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RequestServiceScreen()),
              ),
              icon: const Icon(Icons.post_add),
              tooltip: marketText(
                context,
                'Post Requirement',
                'ज़रूरत पोस्ट करें',
              ),
            ),
          ],
          title: Text(
            l10n.myRequestsTitle,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          bottom: TabBar(
            isScrollable: true,
            labelColor: AppColors.brand,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.brand,
            tabs: [
              Tab(text: l10n.allRequestsTab),
              Tab(text: l10n.pendingTab),
              Tab(text: l10n.acceptedTab),
              Tab(text: l10n.inProgressTab),
              Tab(text: l10n.completedTab),
              Tab(text: l10n.cancelledTab),
            ],
          ),
        ),
        body: FutureBuilder<List<ServiceRequest>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: FilledButton.icon(
                  onPressed: _refresh,
                  icon: const Icon(Icons.refresh),
                  label: Text(
                    marketText(context, 'Retry requests', 'अनुरोध फिर आज़माएँ'),
                  ),
                ),
              );
            }
            final requests = snapshot.data ?? const <ServiceRequest>[];
            return MarketRecords(
              builder: (c, store, rows) => TabBarView(
                children: [
                  _RequestList(requests: requests, market: rows),
                  _RequestList(
                    market: rows
                        .where(
                          (r) => [
                            MarketState.awaiting,
                            MarketState.submitted,
                            MarketState.finding,
                            MarketState.unmatched,
                          ].contains(r.state),
                        )
                        .toList(),
                    requests: requests
                        .where((r) => r.status == RequestStatus.pending)
                        .toList(),
                  ),
                  _RequestList(
                    market: rows
                        .where(
                          (r) => [
                            MarketState.matched,
                            MarketState.quotation,
                            MarketState.confirmed,
                            MarketState.scheduled,
                          ].contains(r.state),
                        )
                        .toList(),
                    requests: requests
                        .where((r) => r.status == RequestStatus.accepted)
                        .toList(),
                  ),
                  _RequestList(
                    market: rows
                        .where((r) => r.state == MarketState.working)
                        .toList(),
                    requests: requests
                        .where((r) => r.status == RequestStatus.inProgress)
                        .toList(),
                  ),
                  _RequestList(
                    market: rows
                        .where((r) => r.state == MarketState.completed)
                        .toList(),
                    requests: requests
                        .where((r) => r.status == RequestStatus.completed)
                        .toList(),
                  ),
                  _RequestList(
                    market: rows
                        .where((r) => r.state == MarketState.cancelled)
                        .toList(),
                    requests: requests
                        .where((r) => r.status == RequestStatus.cancelled)
                        .toList(),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RequestList extends StatelessWidget {
  const _RequestList({required this.requests, this.market = const []});

  final List<Requirement> market;

  final List<ServiceRequest> requests;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (requests.isEmpty && market.isEmpty) {
      return CustomerEmptyState(
        icon: Icons.assignment_outlined,
        title: l10n.emptyNoRequestsTitle,
        message: l10n.emptyNoRequestsHint,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: market.length + requests.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index < market.length) {
          final r = market[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.assignment_outlined),
              title: Text(r.input.title),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${stateText(context, r.state)} · ${r.input.area}'),
                  if (r.confirmedService) ReviewAction(r),
                ],
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => MarketTracking(r.id)),
              ),
            ),
          );
        }
        final r = requests[index - market.length];
        return _RequestCard(request: r);
      },
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request});

  final ServiceRequest request;

  Color _statusColor(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending:
        return Colors.orange;
      case RequestStatus.accepted:
        return Colors.blue;
      case RequestStatus.inProgress:
        return Colors.deepPurple;
      case RequestStatus.completed:
        return Colors.green;
      case RequestStatus.cancelled:
        return Colors.red;
    }
  }

  String _statusText(RequestStatus status, AppLocalizations l10n) {
    switch (status) {
      case RequestStatus.pending:
        return l10n.pendingTab;
      case RequestStatus.accepted:
        return l10n.acceptedTab;
      case RequestStatus.inProgress:
        return l10n.inProgressTab;
      case RequestStatus.completed:
        return l10n.completedTab;
      case RequestStatus.cancelled:
        return l10n.cancelledTab;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => RequirementDetailScreen(
              requirementId: request.id,
              title: request.serviceName,
            ),
          ),
        );
      },
      child: WorkspacePanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    request.serviceName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor(request.status).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _statusText(request.status, l10n),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _statusColor(request.status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${marketText(context, 'Legacy demo', 'पूर्व डेमो')} · ${l10n.requestIdLabel}: ${request.id}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              '${request.professionalName} • ${request.date}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              request.location,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
