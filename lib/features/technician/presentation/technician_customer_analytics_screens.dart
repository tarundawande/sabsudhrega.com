import 'package:flutter/material.dart';

import '../data/technician_marketplace_repository.dart';
import '../domain/technician_marketplace_models.dart';

class TechnicianCustomersScreen extends StatelessWidget {
  const TechnicianCustomersScreen({super.key, required this.identity});

  final TechnicianIdentity identity;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Customers')),
    body: FutureBuilder<TechnicianDashboardSnapshot>(
      future: DemoTechnicianMarketplaceRepository(identity: identity)
          .dashboard(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(child: Text('Unable to load customers.'));
        }
        final jobs = snapshot.data!.jobs;
        if (jobs.isEmpty) {
          return const Center(
            child: Text('Accepted jobs will create customer records here.'),
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '${jobs.length} accepted service relationship${jobs.length == 1 ? '' : 's'}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            for (final job in jobs)
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.business_outlined),
                  ),
                  title: Text(job.requirement.input.title),
                  subtitle: Text(
                    '${job.requirement.input.area}\n'
                    '${_stateLabel(job)} · ${_contactLabel(job)}',
                  ),
                  isThreeLine: true,
                ),
              ),
          ],
        );
      },
    ),
  );

  String _contactLabel(MarketplaceTechnicianJob job) =>
      job.contactGranted ? 'Contact consent granted' : 'Contact protected';
}

class TechnicianAnalyticsScreen extends StatelessWidget {
  const TechnicianAnalyticsScreen({super.key, required this.identity});

  final TechnicianIdentity identity;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Analytics')),
    body: FutureBuilder<TechnicianDashboardSnapshot>(
      future: DemoTechnicianMarketplaceRepository(identity: identity)
          .dashboard(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(child: Text('Unable to load analytics.'));
        }
        final dashboard = snapshot.data!;
        final completed = dashboard.jobs
            .where((job) => job.viewState == TechnicianJobViewState.completed)
            .length;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Card(
              child: ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Local marketplace analytics'),
                subtitle: Text(
                  'Metrics are derived from accepted jobs, current leads and verified reviews.',
                ),
              ),
            ),
            const SizedBox(height: 12),
            _Metric(label: 'Open leads', value: '${dashboard.leads.length}'),
            _Metric(label: 'Active jobs', value: '${dashboard.activeJobs}'),
            _Metric(label: 'Completed jobs', value: '$completed'),
            _Metric(
              label: 'Verified reviews',
              value: '${dashboard.reviews.length}',
            ),
            _Metric(
              label: 'Average rating',
              value:
                  dashboard.averageRating?.toStringAsFixed(1) ?? 'No reviews',
            ),
          ],
        );
      },
    ),
  );
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      title: Text(label),
      trailing: Text(value, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

String _stateLabel(MarketplaceTechnicianJob job) => switch (job.viewState) {
  TechnicianJobViewState.awaitingQuotation => 'Awaiting quotation',
  TechnicianJobViewState.quotationIssued => 'Quotation issued',
  TechnicianJobViewState.awaitingBooking => 'Awaiting booking',
  TechnicianJobViewState.scheduled => 'Scheduled',
  TechnicianJobViewState.working => 'In progress',
  TechnicianJobViewState.awaitingCompletion => 'Report submitted',
  TechnicianJobViewState.completed => 'Completed',
  TechnicianJobViewState.cancelled => 'Cancelled',
};
