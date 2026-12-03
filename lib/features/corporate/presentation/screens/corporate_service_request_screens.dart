import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:sabsudhrega_frontend/core/theme/app_colors.dart';
import 'package:sabsudhrega_frontend/core/theme/app_spacing.dart';
import 'package:sabsudhrega_frontend/core/widgets/demo_ui_widgets.dart';
import 'package:sabsudhrega_frontend/features/corporate/data/corporate_service_request_repository.dart';
import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_models.dart';
import 'package:sabsudhrega_frontend/features/corporate/domain/corporate_service_request.dart';
import 'package:sabsudhrega_frontend/l10n/app_localizations.dart';

class CorporateOneTimeServiceScreen extends StatefulWidget {
  const CorporateOneTimeServiceScreen({
    super.key,
    required this.provider,
    this.organizationId = 'demo_corporate',
  });

  final CorporateProvider provider;
  final String organizationId;

  @override
  State<CorporateOneTimeServiceScreen> createState() =>
      _CorporateOneTimeServiceScreenState();
}

/// Compatibility route for existing compact-layout coverage and callers.
class RaiseMaintenanceRequestScreen extends CorporateOneTimeServiceScreen {
  const RaiseMaintenanceRequestScreen({super.key})
    : super(
        provider: const CorporateProvider(
          id: 'CP-1',
          name: 'CoolCare Services Pvt. Ltd.',
          verified: true,
          contractSummary: 'Pune coverage and annual maintenance',
        ),
      );
}

class _CorporateOneTimeServiceScreenState
    extends State<CorporateOneTimeServiceScreen> {
  late final CorporateServiceRequestRepository _repository;
  final _formKey = GlobalKey<FormState>();
  final _requirements = TextEditingController();
  final _attachments = TextEditingController();
  String _service = 'AC repair';
  String _branch = 'Plant 1';
  String _date = '25 Nov 2026';
  String _time = '10:00 AM - 12:00 PM';
  int _step = 0;
  CorporateServiceRequest? _submitted;

  @override
  void initState() {
    super.initState();
    _repository = CorporateServiceRequestRepository(
      organizationId: widget.organizationId,
    );
    _restoreDraft();
  }

  Future<void> _restoreDraft() async {
    final draft = await _repository.loadDraft();
    if (!mounted ||
        draft == null ||
        draft['providerId'] != widget.provider.id) {
      return;
    }
    setState(() {
      _service = draft['service'] as String? ?? _service;
      _branch = draft['branch'] as String? ?? _branch;
      _date = draft['date'] as String? ?? _date;
      _time = draft['time'] as String? ?? _time;
      _requirements.text = draft['requirements'] as String? ?? '';
      _attachments.text = draft['attachments'] as String? ?? '';
    });
  }

  @override
  void dispose() {
    _requirements.dispose();
    _attachments.dispose();
    super.dispose();
  }

  Map<String, dynamic> _draft() => <String, dynamic>{
    'providerId': widget.provider.id,
    'service': _service,
    'branch': _branch,
    'date': _date,
    'time': _time,
    'requirements': _requirements.text.trim(),
    'attachments': _attachments.text.trim(),
  };

  Future<void> _saveDraft() async {
    await _repository.saveDraft(_draft());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.serviceDraftSavedMessage),
      ),
    );
  }

  void _review() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _step = 1);
  }

  Future<void> _submit() async {
    final request = CorporateServiceRequest(
      id: 'SR-${DateTime.now().millisecondsSinceEpoch}',
      providerId: widget.provider.id,
      providerName: widget.provider.name,
      service: _service,
      branch: _branch,
      requirements: _requirements.text.trim(),
      preferredDate: _date,
      preferredTime: _time,
      attachments: _attachments.text
          .split('\n')
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toList(),
      status: CorporateServiceRequestStatus.submitted,
      createdAt: DateTime.now(),
    );
    final saved = await _repository.submit(request);
    if (mounted) setState(() => _submitted = saved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_submitted != null) {
      return _Confirmation(request: _submitted!);
    }
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.oneTimeServiceTitle)),
      body: _step == 1
          ? _Review(
              provider: widget.provider,
              service: _service,
              branch: _branch,
              date: _date,
              time: _time,
              requirements: _requirements.text,
              onBack: () => setState(() => _step = 0),
              onSubmit: _submit,
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  const DemoModeBanner(),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    widget.provider.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    initialValue: _service,
                    isExpanded: true,
                    key: const Key('service-request-service'),
                    decoration: InputDecoration(labelText: l10n.serviceLabel),
                    items:
                        [
                              'AC repair',
                              'Electrical inspection',
                              'Plumbing repair',
                            ]
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text(value),
                              ),
                            )
                            .toList(),
                    onChanged: (value) => setState(() => _service = value!),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    initialValue: _branch,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.branchLabel),
                    items: ['Plant 1', 'Plant 2', 'Head Office']
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _branch = value!),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    key: const Key('service-request-requirements'),
                    controller: _requirements,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: l10n.requirementsLabel,
                      hintText: l10n.requirementsHint,
                    ),
                    validator: (value) =>
                        value == null || value.trim().length < 10
                        ? l10n.requirementsValidationMessage
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    initialValue: _date,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.preferredDateLabel,
                    ),
                    items: ['25 Nov 2026', '26 Nov 2026', '27 Nov 2026']
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _date = value!),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    initialValue: _time,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.preferredTimeLabel,
                    ),
                    items: ['10:00 AM - 12:00 PM', '2:00 PM - 4:00 PM']
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _time = value!),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _attachments,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: l10n.attachmentsLabel,
                      helperText: l10n.attachmentsHint,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppPrimaryButton(
                    label: l10n.reviewRequestButton,
                    onPressed: _review,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppSecondaryButton(
                    label: l10n.saveRequestDraftButton,
                    onPressed: _saveDraft,
                  ),
                ],
              ),
            ),
    );
  }
}

class _Review extends StatelessWidget {
  const _Review({
    required this.provider,
    required this.service,
    required this.branch,
    required this.date,
    required this.time,
    required this.requirements,
    required this.onBack,
    required this.onSubmit,
  });
  final CorporateProvider provider;
  final String service;
  final String branch;
  final String date;
  final String time;
  final String requirements;
  final VoidCallback onBack;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        const DemoModeBanner(),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.reviewRequestTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.md),
        Text('${l10n.providerLabel}: ${provider.name}'),
        Text('${l10n.serviceLabel}: $service'),
        Text('${l10n.branchLabel}: $branch'),
        Text('${l10n.preferredDateLabel}: $date'),
        Text('${l10n.preferredTimeLabel}: $time'),
        const SizedBox(height: AppSpacing.sm),
        Text(requirements),
        const SizedBox(height: AppSpacing.lg),
        AppPrimaryButton(
          label: l10n.submitServiceRequestButton,
          onPressed: onSubmit,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSecondaryButton(label: l10n.editRequestButton, onPressed: onBack),
      ],
    );
  }
}

class _Confirmation extends StatelessWidget {
  const _Confirmation({required this.request});
  final CorporateServiceRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.requestConfirmationTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle,
                color: AppColors.success,
                size: 56,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.serviceRequestSubmittedMessage,
                textAlign: TextAlign.center,
              ),
              Text('${l10n.requestIdLabel}: ${request.id}'),
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: l10n.doneButton,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CorporateMyServiceRequestsScreen extends StatefulWidget {
  const CorporateMyServiceRequestsScreen({
    super.key,
    this.organizationId = 'demo_corporate',
  });

  final String organizationId;

  @override
  State<CorporateMyServiceRequestsScreen> createState() =>
      _CorporateMyServiceRequestsScreenState();
}

class _CorporateMyServiceRequestsScreenState
    extends State<CorporateMyServiceRequestsScreen> {
  late final CorporateServiceRequestRepository _repository;
  late Future<List<CorporateServiceRequest>> _future;

  @override
  void initState() {
    super.initState();
    _repository = CorporateServiceRequestRepository(
      organizationId: widget.organizationId,
    );
    _future = _repository.loadRequests();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.myServiceRequestsTitle)),
      backgroundColor: AppColors.background,
      body: FutureBuilder<List<CorporateServiceRequest>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final requests = snapshot.data ?? const <CorporateServiceRequest>[];
          if (requests.isEmpty) {
            return Center(child: Text(l10n.noServiceRequestsMessage));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: requests.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final request = requests[index];
              return ListTile(
                tileColor: Colors.white,
                title: Text(request.providerName),
                subtitle: Text('${request.service} • ${request.branch}'),
                trailing: AppStatusChip(label: request.status.name),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CorporateServiceRequestDetailScreen(
                      request: request,
                      organizationId: widget.organizationId,
                    ),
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

class CorporateServiceRequestDetailScreen extends StatefulWidget {
  const CorporateServiceRequestDetailScreen({
    super.key,
    required this.request,
    this.organizationId = 'demo_corporate',
  });
  final CorporateServiceRequest request;
  final String organizationId;

  @override
  State<CorporateServiceRequestDetailScreen> createState() =>
      _CorporateServiceRequestDetailScreenState();
}

class _CorporateServiceRequestDetailScreenState
    extends State<CorporateServiceRequestDetailScreen> {
  late final CorporateServiceRequestRepository _repository;
  late CorporateServiceRequest _request;

  @override
  void initState() {
    super.initState();
    _repository = CorporateServiceRequestRepository(
      organizationId: widget.organizationId,
    );
    _request = widget.request;
  }

  Future<void> _advance() async {
    final updated = await _repository.advanceStatus(_request.id);
    if (updated != null && mounted) setState(() => _request = updated);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.requestDetailsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const DemoModeBanner(),
          const SizedBox(height: AppSpacing.md),
          Text(
            _request.providerName,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text('${_request.service} • ${_request.branch}'),
          Text('${_request.preferredDate} • ${_request.preferredTime}'),
          const SizedBox(height: AppSpacing.md),
          Text(_request.requirements),
          const SizedBox(height: AppSpacing.md),
          Text('${l10n.statusLabel}: ${_request.status.name}'),
          const SizedBox(height: AppSpacing.md),
          if (_request.status != CorporateServiceRequestStatus.completed)
            AppPrimaryButton(
              label: l10n.simulateNextStatusButton,
              onPressed: _advance,
            ),
        ],
      ),
    );
  }
}

Future<void> launchDemoContact(BuildContext context, Uri uri) async {
  final l10n = AppLocalizations.of(context)!;
  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!context.mounted || opened) return;
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(l10n.demoContactUnavailableMessage)));
}
