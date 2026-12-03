import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:sabsudhrega_frontend/features/demo_data/demo_data_models.dart';
import 'package:sabsudhrega_frontend/features/demo_data/demo_data_store.dart';

class DemoMarketplaceMetrics extends StatefulWidget {
  const DemoMarketplaceMetrics({super.key, required this.role});

  final String role;

  @override
  State<DemoMarketplaceMetrics> createState() => _DemoMarketplaceMetricsState();
}

class _DemoMarketplaceMetricsState extends State<DemoMarketplaceMetrics> {
  late Future<DemoDataSnapshot> _future;

  @override
  void initState() {
    super.initState();
    _future = Future<DemoDataSnapshot>.value(DemoDataStore.snapshot);
  }

  Future<void> _resetDemoData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset demo data?'),
        content: const Text(
          'This regenerates only the central fictional marketplace seed. '
          'Your saved profiles, requests and other local records are not deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final data = await DemoDataStore.reset();
    if (!mounted) return;
    setState(() => _future = Future<DemoDataSnapshot>.value(data));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fictional demo data regenerated locally')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _future,
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data == null) return const SizedBox(height: 82);
        final metrics = switch (widget.role) {
          'customer' => [
            ('Services', data.services.length),
            ('Providers', data.technicians.length + data.companies.length),
            ('Reviews', data.reviews.length),
          ],
          'technician' => [
            ('Requests', data.requests.length),
            ('Completed', data.work.length),
            ('Reviews', data.reviews.length),
          ],
          'company' => [
            ('Services', data.services.length),
            ('Technicians', data.technicians.length),
            ('AMCs', data.amcContracts.length),
          ],
          _ => [
            ('Branches', data.corporates.first['branches'] as int),
            ('AMCs', data.amcContracts.length),
            ('Invoices', data.invoices.length),
          ],
        };
        return Card(
          color: AppColors.accentSurface,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Demo marketplace data',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _resetDemoData,
                      child: const Text('Reset'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final metric in metrics)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${metric.$2}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              metric.$1,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
