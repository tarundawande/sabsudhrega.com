import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:sabsudhrega_frontend/core/theme/workspace_widgets.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

import '../../auth/data/demo_session_store.dart';
import '../../customer/data/marketplace_store.dart';
import '../../customer/domain/public_profile_models.dart';
import '../../customer/domain/service_review.dart';
import '../data/technician_kyc_repository.dart';
import '../../auth/domain/technician_registration_data.dart';
import '../domain/technician_marketplace_models.dart';

bool isValidTechnicianAvailability({
  required String start,
  required String end,
  required String timezone,
  required int dailyCapacity,
}) {
  final timePattern = RegExp(r'^(0[1-9]|1[0-2]):[0-5][0-9] (AM|PM)$');
  return timePattern.hasMatch(start) &&
      timePattern.hasMatch(end) &&
      timezone.trim().isNotEmpty &&
      timezone.trim().length <= 64 &&
      dailyCapacity >= 1 &&
      dailyCapacity <= 50;
}

class TechnicianAvailabilityScreen extends StatefulWidget {
  const TechnicianAvailabilityScreen({super.key});

  @override
  State<TechnicianAvailabilityScreen> createState() =>
      _TechnicianAvailabilityScreenState();
}

class _TechnicianAvailabilityScreenState
    extends State<TechnicianAvailabilityScreen> {
  static const _key = 'technician_demo_availability';
  final days = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  late Map<String, bool> enabled;
  String start = '09:00 AM';
  String end = '06:00 PM';
  String timezone = 'Asia/Kolkata';
  int dailyCapacity = 4;
  bool onLeave = false;

  @override
  void initState() {
    super.initState();
    enabled = {for (final day in days) day: day != 'Sun'};
    _load();
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    final key = await _scopedKey();
    final stored = preferences.getStringList(key);
    if (!mounted) return;
    setState(() {
      if (stored != null) {
        for (final day in days) {
          enabled[day] = stored.contains(day);
        }
      }
      start = preferences.getString('$key:start') ?? start;
      end = preferences.getString('$key:end') ?? end;
      timezone = preferences.getString('$key:timezone') ?? timezone;
      dailyCapacity = preferences.getInt('$key:capacity') ?? dailyCapacity;
      onLeave = preferences.getBool('$key:leave') ?? onLeave;
    });
  }

  Future<void> _save() async {
    if (!isValidTechnicianAvailability(
      start: start,
      end: end,
      timezone: timezone,
      dailyCapacity: dailyCapacity,
    )) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter valid availability values')),
        );
      }
      return;
    }
    final preferences = await SharedPreferences.getInstance();
    final key = await _scopedKey();
    await preferences.setStringList(
      key,
      enabled.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList(),
    );
    await preferences.setString('$key:start', start);
    await preferences.setString('$key:end', end);
    await preferences.setString('$key:timezone', timezone);
    await preferences.setInt('$key:capacity', dailyCapacity);
    await preferences.setBool('$key:leave', onLeave);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Availability saved locally')));
  }

  Future<String> _scopedKey() async =>
      '$_key:${(await DemoSessionStore.load())?.id ?? 'demo_technician'}';

  Future<void> _editDispatchSettings() async {
    var timezoneValue = timezone;
    var capacityValue = dailyCapacity.toString();
    final values = await showDialog<(String, int)?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit dispatch settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: timezone,
              onChanged: (value) => timezoneValue = value,
              decoration: const InputDecoration(labelText: 'Timezone'),
            ),
            TextFormField(
              initialValue: dailyCapacity.toString(),
              onChanged: (value) => capacityValue = value,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Daily capacity (1-50)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final capacity = int.tryParse(capacityValue.trim());
              if (capacity == null ||
                  !isValidTechnicianAvailability(
                    start: start,
                    end: end,
                    timezone: timezoneValue,
                    dailyCapacity: capacity,
                  )) {
                return;
              }
              Navigator.pop(context, (timezoneValue.trim(), capacity));
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    if (values == null || !mounted) return;
    setState(() {
      timezone = values.$1;
      dailyCapacity = values.$2;
    });
  }

  Future<void> _editHours() async {
    var startValue = start;
    var endValue = end;
    final values = await showDialog<(String, String)?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit working hours'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: start,
              onChanged: (value) => startValue = value,
              decoration: const InputDecoration(
                labelText: 'Start (hh:mm AM/PM)',
              ),
            ),
            TextFormField(
              initialValue: end,
              onChanged: (value) => endValue = value,
              decoration: const InputDecoration(labelText: 'End (hh:mm AM/PM)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!isValidTechnicianAvailability(
                start: startValue.trim(),
                end: endValue.trim(),
                timezone: timezone,
                dailyCapacity: dailyCapacity,
              )) {
                return;
              }
              Navigator.pop(context, (startValue.trim(), endValue.trim()));
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    if (values == null || !mounted) return;
    setState(() {
      start = values.$1;
      end = values.$2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.availabilityTitle),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          WorkspacePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Working days',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                ...days.map(
                  (day) => SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(day),
                    value: enabled[day] ?? false,
                    onChanged: (value) => setState(() => enabled[day] = value),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          WorkspacePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dispatch readiness',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Accept new leads during schedule'),
                  value: !onLeave,
                  onChanged: (value) => setState(() => onLeave = !value),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Timezone: $timezone'),
                  subtitle: Text('Capacity: $dailyCapacity jobs per day'),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: _editDispatchSettings,
                  ),
                ),
                Text(
                  onLeave ? 'On leave: local demo eligibility is paused.' : 'Online state and schedule are separate local demo signals.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          WorkspacePanel(
            child: Row(
              children: [
                Expanded(child: Text('Hours: $start - $end')),
                TextButton(onPressed: _editHours, child: const Text('Change')),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: _save,
            child: const Text('Save availability'),
          ),
        ],
      ),
    );
  }
}

class TechnicianEarningsScreen extends StatelessWidget {
  const TechnicianEarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.earningsPayoutTitle),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          WorkspacePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'November 2026 earnings',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                SizedBox(height: 6),
                Text(
                  '₹42,800',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Demo amount, not a payment confirmation.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...const [
            ('12 Nov 2026', 'AC Service & Cleaning', '₹2,400'),
            ('10 Nov 2026', 'Fan Repair', '₹1,800'),
            ('05 Nov 2026', 'Electrical inspection', '₹3,200'),
          ].map(
            (entry) => WorkspacePanel(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(entry.$2),
                subtitle: Text(entry.$1),
                trailing: Text(
                  entry.$3,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TechnicianDocumentsScreen extends StatefulWidget {
  const TechnicianDocumentsScreen({super.key, this.accountId});

  final String? accountId;

  @override
  State<TechnicianDocumentsScreen> createState() =>
      _TechnicianDocumentsScreenState();
}

class _TechnicianDocumentsScreenState extends State<TechnicianDocumentsScreen> {
  final _repository = const TechnicianKycRepository();
  late Future<TechnicianKycSubmission> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<TechnicianKycSubmission> _load() async {
    final account = widget.accountId ?? (await DemoSessionStore.load())?.id;
    return _repository.load(account ?? 'demo_technician');
  }

  void _refresh() => setState(() => _future = _load());

  Future<void> _saveDocument(String type) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add $type'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Demo file label'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save label'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    final current = await _future;
    final updated = type == 'identity proof'
        ? current.copyWith(identityFileName: name)
        : type == 'address proof'
        ? current.copyWith(addressFileName: name)
        : current.copyWith(profilePhotoName: name);
    await _repository.save(updated);
    if (mounted) _refresh();
  }

  Future<void> _action(
    Future<TechnicianKycSubmission> Function(TechnicianKycSubmission) action,
  ) async {
    final current = await _future;
    await action(current);
    if (mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.documentsKycTitle),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: FutureBuilder<TechnicianKycSubmission>(
        future: _future,
        builder: (context, snapshot) {
          final submission = snapshot.data;
          if (submission == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final status = submission.status.name;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Local demo verification state. Files are labels only; no document bytes are uploaded.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              WorkspacePanel(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    submission.status == KycStatus.verified
                        ? Icons.verified
                        : submission.status == KycStatus.rejected
                        ? Icons.error_outline
                        : Icons.pending_outlined,
                    color: submission.status == KycStatus.verified
                        ? AppColors.success
                        : AppColors.brand,
                  ),
                  title: Text('KYC status: $status'),
                  subtitle: Text(
                    submission.rejectionReason ??
                        'Backend verification is required for production.',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _documentTile('identity proof', submission.identityFileName),
              _documentTile('address proof', submission.addressFileName),
              _documentTile('profile photo', submission.profilePhotoName),
              const SizedBox(height: 12),
              if (submission.status == KycStatus.rejected)
                FilledButton.icon(
                  onPressed: () => _action(_repository.resubmit),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Resubmit for review'),
                ),
              if (submission.status == KycStatus.pending)
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () => _action(_repository.reject),
                      child: const Text('Simulate rejection'),
                    ),
                    FilledButton(
                      onPressed: () => _action(_repository.verify),
                      child: const Text('Simulate verification'),
                    ),
                  ],
                ),
              if (submission.status == KycStatus.verified)
                OutlinedButton(
                  onPressed: () => _action(_repository.reject),
                  child: const Text('Simulate review change'),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _documentTile(String type, String? name) => WorkspacePanel(
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(type),
      subtitle: Text(name ?? 'No demo file label added'),
      trailing: TextButton(
        onPressed: () => _saveDocument(type),
        child: Text(name == null ? 'Add' : 'Replace'),
      ),
    ),
  );
}

class TechnicianRatingsScreen extends StatelessWidget {
  const TechnicianRatingsScreen({super.key, required this.identity});

  final TechnicianIdentity identity;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.ratingsReviewsTitle),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: FutureBuilder<List<PublishedServiceReview>>(
        future: MarketplaceStore.publishedFor(identity.providerId),
        builder: (context, snapshot) {
          final reviews = snapshot.data ?? const <PublishedServiceReview>[];
          final summary = ReviewSummary(reviews.map((review) => review.stars));
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              WorkspacePanel(
                child: Text(
                  summary.total == 0
                      ? 'No verified reviews yet'
                      : '★ ${summary.average!.toStringAsFixed(1)} average\n${summary.total} verified job reviews',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (final review in reviews)
                WorkspacePanel(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.star, color: Colors.amber),
                    title: Text('★ ${review.stars}'),
                    subtitle: Text(
                      review.text.isEmpty
                          ? 'Verified completed job'
                          : review.text,
                    ),
                  ),
                ),
              if (reviews.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No published verified reviews yet.'),
                ),
            ],
          );
        },
      ),
    );
  }
}
