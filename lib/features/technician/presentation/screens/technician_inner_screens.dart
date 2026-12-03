import 'package:sabsudhrega_frontend/core/theme/workspace_widgets.dart';
import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:sabsudhrega_frontend/core/theme/app_spacing.dart';
import 'package:sabsudhrega_frontend/core/widgets/profile_widgets.dart';
import 'package:flutter/material.dart';

import 'package:sabsudhrega_frontend/features/auth/domain/demo_account.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_profile_store.dart';
import 'package:sabsudhrega_frontend/features/auth/data/demo_session_store.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/demo_profile_editor.dart';
import 'package:sabsudhrega_frontend/features/auth/presentation/signup_view.dart';
import 'package:sabsudhrega_frontend/features/language/presentation/language_selector_screen.dart';
import 'package:sabsudhrega_frontend/features/legal/presentation/legal_hub_screen.dart';
import 'package:sabsudhrega_frontend/features/technician/data/technician_repository.dart';
import 'package:sabsudhrega_frontend/features/technician/domain/technician_models.dart';
import 'package:sabsudhrega_frontend/features/technician/presentation/technician_account_screens.dart';
import 'package:sabsudhrega_frontend/features/operations/presentation/operations_hub_screen.dart';
import 'package:sabsudhrega_frontend/features/operations/presentation/operations_module_screens.dart';
import 'package:sabsudhrega_frontend/features/workforce/presentation/workforce_screens.dart';
import 'package:sabsudhrega_frontend/features/technician/domain/technician_marketplace_models.dart';
import 'package:sabsudhrega_frontend/features/technician/presentation/technician_marketplace_screens.dart';
import 'package:sabsudhrega_frontend/features/technician/presentation/technician_business_screens.dart';
import 'package:sabsudhrega_frontend/features/technician/presentation/technician_support_screens.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class TechnicianRequirementsScreen extends StatefulWidget {
  const TechnicianRequirementsScreen({super.key});

  @override
  State<TechnicianRequirementsScreen> createState() =>
      _TechnicianRequirementsScreenState();
}

class _TechnicianRequirementsScreenState
    extends State<TechnicianRequirementsScreen> {
  final TechnicianRepository _repository = const DemoTechnicianRepository();
  late Future<List<TechnicianRequirement>> _future;
  final Map<String, String> _statuses = <String, String>{};

  @override
  void initState() {
    super.initState();
    _future = _repository.loadRequirements();
  }

  Future<void> _setStatus(
    TechnicianRequirement requirement,
    String status,
  ) async {
    await _repository.updateRequirementStatus(requirement.id, status);
    if (!mounted) return;
    setState(() => _statuses[requirement.id] = status);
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
          l10n.technicianRequirementsTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<List<TechnicianRequirement>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snapshot.data ?? const <TechnicianRequirement>[];
          if (list.isEmpty) {
            return Center(child: Text(l10n.emptyNoRequestsTitle));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final r = list[index];
              return WorkspacePanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.service,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      r.summary,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '${r.location} • ${r.postedDate}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (_statuses[r.id] != null)
                      Text(
                        _statuses[r.id]!,
                        style: const TextStyle(
                          color: AppColors.brand,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    if (_statuses[r.id] == null)
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton(
                            onPressed: () => _setStatus(r, 'Declined'),
                            child: const Text('Decline'),
                          ),
                          ElevatedButton(
                            onPressed: () => _setStatus(r, 'Accepted'),
                            child: const Text('Accept'),
                          ),
                        ],
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class TechnicianJobsScreen extends StatefulWidget {
  const TechnicianJobsScreen({super.key});

  @override
  State<TechnicianJobsScreen> createState() => _TechnicianJobsScreenState();
}

class _TechnicianJobsScreenState extends State<TechnicianJobsScreen> {
  final TechnicianRepository _repository = const DemoTechnicianRepository();
  late Future<List<TechnicianJob>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repository.loadJobs();
  }

  Future<void> _advance(TechnicianJob job) async {
    final next = switch (job.status) {
      'Upcoming' => 'In Progress',
      'In Progress' => 'Completed',
      _ => 'Completed',
    };
    await _repository.updateJobStatus(job.id, next);
    if (!mounted) return;
    setState(() => _future = _repository.loadJobs());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          title: Text(
            l10n.technicianJobsTitle,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Upcoming'),
              Tab(text: 'In Progress'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: FutureBuilder<List<TechnicianJob>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final jobs = snapshot.data ?? const <TechnicianJob>[];
            return TabBarView(
              children: [
                _JobList(
                  jobs: jobs.where((j) => j.status == 'Upcoming').toList(),
                  onAdvance: _advance,
                ),
                _JobList(
                  jobs: jobs.where((j) => j.status == 'In Progress').toList(),
                  onAdvance: _advance,
                ),
                _JobList(
                  jobs: jobs.where((j) => j.status == 'Completed').toList(),
                  onAdvance: _advance,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _JobList extends StatelessWidget {
  const _JobList({required this.jobs, required this.onAdvance});
  final List<TechnicianJob> jobs;
  final Future<void> Function(TechnicianJob job) onAdvance;

  @override
  Widget build(BuildContext context) {
    if (jobs.isEmpty) {
      return Center(child: Text('No jobs'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: jobs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final j = jobs[index];
        return WorkspacePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                j.customerName,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                j.service,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              Text(
                '${j.schedule} • ${j.location}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              if (j.status != 'Completed')
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => onAdvance(j),
                    icon: const Icon(Icons.arrow_forward, size: 16),
                    label: Text(
                      j.status == 'Upcoming' ? 'Start job' : 'Complete',
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class TechnicianServicesScreen extends StatefulWidget {
  const TechnicianServicesScreen({super.key});

  @override
  State<TechnicianServicesScreen> createState() =>
      _TechnicianServicesScreenState();
}

class _TechnicianServicesScreenState extends State<TechnicianServicesScreen> {
  final TechnicianRepository _repository = const DemoTechnicianRepository();
  late Future<List<TechnicianService>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repository.loadServices();
  }

  Future<void> _edit([TechnicianService? existing]) async {
    final category = TextEditingController(text: existing?.category ?? '');
    final subcategory = TextEditingController(
      text: existing?.subcategory ?? '',
    );
    final description = TextEditingController(
      text: existing?.description ?? '',
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'Add service' : 'Edit service'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: category,
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            TextField(
              controller: subcategory,
              decoration: const InputDecoration(labelText: 'Service'),
            ),
            TextField(
              controller: description,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (category.text.trim().isEmpty ||
                  subcategory.text.trim().isEmpty) {
                return;
              }
              await _repository.saveService(
                TechnicianService(
                  id:
                      existing?.id ??
                      'TS-${DateTime.now().millisecondsSinceEpoch}',
                  category: category.text.trim(),
                  subcategory: subcategory.text.trim(),
                  experience: existing?.experience ?? 1,
                  description: description.text.trim(),
                ),
              );
              if (context.mounted) Navigator.pop(context, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    category.dispose();
    subcategory.dispose();
    description.dispose();
    if (saved == true && mounted) {
      setState(() => _future = _repository.loadServices());
    }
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
          l10n.technicianServicesTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<List<TechnicianService>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final services = snapshot.data ?? const <TechnicianService>[];
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: services.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              if (index == services.length) {
                return ElevatedButton(
                  onPressed: _edit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brand,
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                  child: Text(l10n.addServiceButton),
                );
              }
              final s = services[index];
              return WorkspacePanel(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${s.category} - ${s.subcategory}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '${s.experience} yrs • ${s.description}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => _edit(s),
                      child: Text(l10n.editButton),
                    ),
                    Switch(
                      value: s.active,
                      onChanged: (value) async {
                        await _repository.saveService(
                          s.copyWith(active: value),
                        );
                        if (mounted) {
                          setState(() => _future = _repository.loadServices());
                        }
                      },
                    ),
                    IconButton(
                      tooltip: 'Delete service',
                      onPressed: () async {
                        await _repository.deleteService(s.id);
                        if (mounted) {
                          setState(() => _future = _repository.loadServices());
                        }
                      },
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class TechnicianLocationsScreen extends StatefulWidget {
  const TechnicianLocationsScreen({super.key});

  @override
  State<TechnicianLocationsScreen> createState() =>
      _TechnicianLocationsScreenState();
}

class _TechnicianLocationsScreenState extends State<TechnicianLocationsScreen> {
  final TechnicianRepository _repository = const DemoTechnicianRepository();
  late Future<List<TechnicianLocation>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repository.loadLocations();
  }

  Future<void> _edit([TechnicianLocation? existing]) async {
    final label = TextEditingController(text: existing?.label ?? '');
    final area = TextEditingController(text: existing?.area ?? '');
    final city = TextEditingController(text: existing?.city ?? 'Pune');
    final pincode = TextEditingController(text: existing?.pincode ?? '');
    final radius = TextEditingController(
      text: (existing?.serviceRadiusKm ?? 10).toString(),
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'Add location' : 'Edit location'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: label,
              decoration: const InputDecoration(labelText: 'Label'),
            ),
            TextField(
              controller: area,
              decoration: const InputDecoration(labelText: 'Area'),
            ),
            TextField(
              controller: city,
              decoration: const InputDecoration(labelText: 'City'),
            ),
            TextField(
              controller: pincode,
              decoration: const InputDecoration(labelText: 'Pincode'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: radius,
              decoration: const InputDecoration(
                labelText: 'Service radius (km)',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (label.text.trim().isEmpty ||
                  area.text.trim().isEmpty ||
                  pincode.text.trim().isEmpty ||
                  (double.tryParse(radius.text.trim()) ?? 0) <= 0) {
                return;
              }
              await _repository.saveLocation(
                TechnicianLocation(
                  id:
                      existing?.id ??
                      'TL-${DateTime.now().millisecondsSinceEpoch}',
                  label: label.text.trim(),
                  state: existing?.state ?? 'Maharashtra',
                  city: city.text.trim(),
                  area: area.text.trim(),
                  pincode: pincode.text.trim(),
                  isPrimary: existing?.isPrimary ?? false,
                  serviceRadiusKm: double.parse(radius.text.trim()),
                ),
              );
              if (context.mounted) Navigator.pop(context, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    label.dispose();
    area.dispose();
    city.dispose();
    pincode.dispose();
    radius.dispose();
    if (saved == true && mounted) {
      setState(() => _future = _repository.loadLocations());
    }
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
          l10n.technicianLocationsTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<List<TechnicianLocation>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final locations = snapshot.data ?? const <TechnicianLocation>[];
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: locations.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              if (index == locations.length) {
                return ElevatedButton(
                  onPressed: _edit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brand,
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                  child: Text(l10n.addLocationButton),
                );
              }
              final loc = locations[index];
              return WorkspacePanel(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loc.label,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '${loc.display} • ${loc.serviceRadiusKm.toStringAsFixed(1)} km coverage',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (loc.isPrimary)
                            Text(
                              l10n.primaryLocationLabel,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.brand,
                              ),
                            ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => _edit(loc),
                      child: Text(l10n.editButton),
                    ),
                    IconButton(
                      tooltip: 'Set primary location',
                      onPressed: loc.isPrimary
                          ? null
                          : () async {
                              await _repository.saveLocation(
                                loc.copyWith(isPrimary: true),
                              );
                              if (mounted) {
                                setState(
                                  () => _future = _repository.loadLocations(),
                                );
                              }
                            },
                      icon: const Icon(Icons.star_outline),
                    ),
                    IconButton(
                      tooltip: 'Preview serviceability',
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Demo preview: requests within ${loc.serviceRadiusKm.toStringAsFixed(1)} km of ${loc.area} can be considered.',
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.radar_outlined),
                    ),
                    IconButton(
                      tooltip: 'Delete location',
                      onPressed: () async {
                        await _repository.deleteLocation(loc.id);
                        if (mounted) {
                          setState(() => _future = _repository.loadLocations());
                        }
                      },
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class TechnicianPortfolioScreen extends StatefulWidget {
  const TechnicianPortfolioScreen({super.key});

  @override
  State<TechnicianPortfolioScreen> createState() =>
      _TechnicianPortfolioScreenState();
}

class _TechnicianPortfolioScreenState extends State<TechnicianPortfolioScreen> {
  final TechnicianRepository _repository = const DemoTechnicianRepository();
  late Future<List<TechnicianPortfolioItem>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repository.loadPortfolio();
  }

  Future<void> _edit([TechnicianPortfolioItem? existing]) async {
    final title = TextEditingController(text: existing?.title ?? '');
    final category = TextEditingController(text: existing?.category ?? '');
    final description = TextEditingController(
      text: existing?.description ?? '',
    );
    final media = TextEditingController(
      text: existing?.mediaRefs.join(', ') ?? '',
    );
    var beforeAfter = existing?.beforeAfter ?? false;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add work' : 'Edit work'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: category,
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              TextField(
                controller: description,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              TextField(
                controller: media,
                decoration: const InputDecoration(
                  labelText: 'Media labels (comma separated)',
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: beforeAfter,
                onChanged: (value) =>
                    setDialogState(() => beforeAfter = value ?? false),
                title: const Text('Before/after project'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (title.text.trim().isEmpty ||
                    description.text.trim().isEmpty) {
                  return;
                }
                await _repository.savePortfolio(
                  TechnicianPortfolioItem(
                    id:
                        existing?.id ??
                        'TP-${DateTime.now().millisecondsSinceEpoch}',
                    title: title.text.trim(),
                    category: category.text.trim(),
                    description: description.text.trim(),
                    date: existing?.date ?? 'Nov 2026',
                    mediaRefs: media.text
                        .split(',')
                        .map((value) => value.trim())
                        .where((value) => value.isNotEmpty)
                        .toList(),
                    beforeAfter: beforeAfter,
                  ),
                );
                if (context.mounted) Navigator.pop(context, true);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    title.dispose();
    category.dispose();
    description.dispose();
    media.dispose();
    if (saved == true && mounted) {
      setState(() => _future = _repository.loadPortfolio());
    }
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
          l10n.technicianPortfolioTitle,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FutureBuilder<List<TechnicianPortfolioItem>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data ?? const <TechnicianPortfolioItem>[];
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              if (index == items.length) {
                return ElevatedButton(
                  onPressed: _edit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brand,
                    foregroundColor: Colors.white,
                    elevation: 0,
                  ),
                  child: Text(l10n.addWorkButton),
                );
              }
              final item = items[index];
              return WorkspacePanel(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            item.category,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.brand,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.description,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (item.mediaRefs.isNotEmpty || item.beforeAfter)
                            Text(
                              '${item.mediaRefs.length} media label(s)${item.beforeAfter ? ' • before/after' : ''}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.brand,
                              ),
                            ),
                          if (item.date != null)
                            Text(
                              item.date!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Delete work',
                      onPressed: () async {
                        await _repository.deletePortfolio(item.id);
                        if (mounted) {
                          setState(() => _future = _repository.loadPortfolio());
                        }
                      },
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class TechnicianProfileScreen extends StatefulWidget {
  const TechnicianProfileScreen({super.key, this.account});

  final DemoAccount? account;

  @override
  State<TechnicianProfileScreen> createState() =>
      _TechnicianProfileScreenState();
}

class _TechnicianProfileScreenState extends State<TechnicianProfileScreen> {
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
    final name = account?.displayName ?? l10n.technicianFallbackName;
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
          l10n.technicianProfileTitle2,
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
            icon: Icons.engineering_outlined,
            trailing: VerificationBadge(
              label: l10n.profileVerificationPending,
              pending: true,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ProfileSection(
            title: l10n.profileProfessionalSection,
            children: [
              ProfileOptionTile(
                icon: Icons.edit_outlined,
                title: l10n.editProfileButton2,
                onTap: () => _editProfile(context),
              ),
              ProfileOptionTile(
                icon: Icons.assignment_outlined,
                title: l10n.technicianRequirementsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TechnicianLeadsScreen(
                      identity: TechnicianIdentity.forAccount(account?.id),
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.work_outline,
                title: l10n.technicianJobsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TechnicianJobsLifecycleScreen(
                      identity: TechnicianIdentity.forAccount(account?.id),
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.assignment_turned_in_outlined,
                title: l10n.workforceWorkOrdersTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TechnicianWorkforceJobsScreen(
                      technicianId: TechnicianIdentity.forAccount(account?.id)
                          .employeeId,
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.description_outlined,
                title: l10n.contractsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => OperationsHubScreen(
                      role: 'technician',
                      accountId: account?.id ?? 'demo_technician',
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.miscellaneous_services_outlined,
                title: l10n.skillsCategoriesTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const TechnicianServicesScreen(),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.work_history_outlined,
                title: l10n.workExperienceTitle,
                onTap: () => _editProfile(context),
              ),
              ProfileOptionTile(
                icon: Icons.location_on_outlined,
                title: l10n.serviceAreasTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const TechnicianLocationsScreen(),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.collections_bookmark_outlined,
                title: l10n.technicianPortfolioTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const TechnicianPortfolioScreen(),
                  ),
                ),
              ),
            ],
          ),
          ProfileSection(
            title: l10n.profilePreferencesSection,
            children: [
              ProfileOptionTile(
                icon: Icons.description_outlined,
                title: l10n.documentsKycTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        TechnicianDocumentsScreen(accountId: account?.id),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.schedule_outlined,
                title: l10n.availabilityTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const TechnicianAvailabilityScreen(),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.tune_outlined,
                title: l10n.workPreferencesTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const TechnicianAvailabilityScreen(),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.payments_outlined,
                title: l10n.earningsPayoutTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TechnicianFinancialScreen(
                      identity: TechnicianIdentity.forAccount(account?.id),
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.account_balance_outlined,
                title: l10n.bankAccountTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const BankDetailsScreen()),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.workspace_premium_outlined,
                title: Localizations.localeOf(context).languageCode == 'hi'
                    ? 'सदस्यता'
                    : 'Membership',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TechnicianSubscriptionScreen(
                      identity: TechnicianIdentity.forAccount(account?.id),
                    ),
                  ),
                ),
              ),
              ProfileOptionTile(
                icon: Icons.star_outline,
                title: l10n.ratingsReviewsTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TechnicianReputationScreen(
                      identity: TechnicianIdentity.forAccount(account?.id),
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
                    builder: (_) =>
                        TechnicianSupportScreen(accountId: account?.id),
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
