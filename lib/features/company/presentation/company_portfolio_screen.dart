import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../data/company_local_repository.dart';
import '../domain/company_local_models.dart';
import '../../notifications/data/local_notification_repository.dart';
import '../../notifications/domain/local_notification_models.dart';

class CompanyPortfolioScreen extends StatefulWidget {
  const CompanyPortfolioScreen({super.key, required this.companyId});
  final String companyId;
  @override
  State<CompanyPortfolioScreen> createState() => _CompanyPortfolioScreenState();
}

class _CompanyPortfolioScreenState extends State<CompanyPortfolioScreen> {
  late final CompanyLocalRepository _repository = CompanyLocalRepository(
    companyId: widget.companyId,
  );
  late Future<List<CompanyPortfolioProject>> _future = _repository
      .loadPortfolio();
  void _refresh() => setState(() => _future = _repository.loadPortfolio());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.companyPortfolioReviews)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.add),
        label: Text(l10n.companyAddProject),
      ),
      body: FutureBuilder<List<CompanyPortfolioProject>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            if (snapshot.hasError) {
              return Center(
                child: FilledButton.icon(
                  onPressed: _refresh,
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.companyRetryPortfolio),
                ),
              );
            }
            return const Center(child: CircularProgressIndicator());
          }
          final projects = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.verified_outlined,
                    color: AppColors.brand,
                  ),
                  title: Text(l10n.companyPublicationBoundaryTitle),
                  subtitle: Text(l10n.companyPublicationBoundaryNotice),
                ),
              ),
              const SizedBox(height: 8),
              if (projects.isEmpty) Text(l10n.companyNoProjects),
              for (final project in projects) _projectCard(project, l10n),
            ],
          );
        },
      ),
    );
  }

  Widget _projectCard(
    CompanyPortfolioProject project,
    AppLocalizations l10n,
  ) => Card(
    child: ListTile(
      isThreeLine: true,
      leading: CircleAvatar(
        child: Icon(
          project.status == CompanyPortfolioStatus.published
              ? Icons.public
              : Icons.photo_library_outlined,
        ),
      ),
      title: Text(
        project.title,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${project.category} · ${project.location}\n${_status(l10n, project.status)} · ${project.media.length} media records',
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (action) async {
          if (action == 'edit') await _edit(project);
          if (action == 'details' && mounted) await _details(project);
          if (action == 'submit') {
            await _repository.submitPortfolio(project.id);
            await LocalNotificationRepository(scopeId: widget.companyId).add(
              category: LocalNotificationCategory.support,
              title: l10n.companyPortfolioSubmitted,
              body: l10n.companyProjectPendingReview,
            );
          }
          if (action == 'delete') await _repository.deletePortfolio(project.id);
          if (mounted && action != 'details') _refresh();
        },
        itemBuilder: (_) => [
          PopupMenuItem(
            value: 'details',
            child: Text(l10n.companyProjectDetails),
          ),
          PopupMenuItem(value: 'edit', child: Text(l10n.companyEditProject)),
          if (project.status == CompanyPortfolioStatus.draft ||
              project.status == CompanyPortfolioStatus.rejected)
            PopupMenuItem(
              value: 'submit',
              child: Text(l10n.companySubmitForReview),
            ),
          PopupMenuItem(value: 'delete', child: Text(l10n.companyDelete)),
        ],
      ),
    ),
  );

  String _status(AppLocalizations l10n, CompanyPortfolioStatus status) =>
      switch (status) {
        CompanyPortfolioStatus.draft => l10n.draftStatus,
        CompanyPortfolioStatus.pendingReview => l10n.pendingReviewStatus,
        CompanyPortfolioStatus.published => l10n.publishedStatus,
        CompanyPortfolioStatus.rejected => l10n.rejectedStatus,
      };

  Future<void> _details(CompanyPortfolioProject project) async {
    final l10n = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(project.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(project.description),
              const SizedBox(height: 12),
              Text(
                l10n.companyMediaMetadata,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              for (final media in project.media)
                Text(
                  '• ${media.name} (${media.kind})${media.before ? ' · ${l10n.companyBefore}' : ''}${media.after ? ' · ${l10n.companyAfter}' : ''}',
                ),
              if (project.reviewerNote.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('${l10n.companyReviewNote}: ${project.reviewerNote}'),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.companyClose),
          ),
        ],
      ),
    );
  }

  Future<void> _edit([CompanyPortfolioProject? existing]) async {
    final l10n = AppLocalizations.of(context)!;
    final title = TextEditingController(text: existing?.title);
    final category = TextEditingController(text: existing?.category);
    final description = TextEditingController(text: existing?.description);
    final location = TextEditingController(text: existing?.location);
    var status = existing?.status ?? CompanyPortfolioStatus.draft;
    var media = [...?existing?.media];
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            existing == null
                ? l10n.companyNewProject
                : l10n.companyEditPortfolioProject,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: title,
                  decoration: InputDecoration(
                    labelText: l10n.companyProjectTitle,
                  ),
                ),
                TextField(
                  controller: category,
                  decoration: InputDecoration(labelText: l10n.companyCategory),
                ),
                TextField(
                  controller: location,
                  decoration: InputDecoration(
                    labelText: l10n.companyLocationLabel,
                  ),
                ),
                TextField(
                  controller: description,
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: l10n.companyDescriptionLabel,
                  ),
                ),
                DropdownButtonFormField<CompanyPortfolioStatus>(
                  initialValue: status,
                  decoration: InputDecoration(
                    labelText: l10n.companyStatusLabel,
                  ),
                  items: [
                    for (final value in _editableStatuses(status))
                      DropdownMenuItem(
                        value: value,
                        child: Text(_status(l10n, value)),
                      ),
                  ],
                  onChanged: (value) =>
                      setDialogState(() => status = value ?? status),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () async {
                        final file = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                        );
                        if (file == null) return;
                        setDialogState(() {
                          media = [
                            ...media,
                            CompanyMediaMetadata(
                              id: 'media-${DateTime.now().microsecondsSinceEpoch}',
                              name: file.name,
                              kind: 'image',
                              before: true,
                            ),
                          ];
                        });
                      },
                      icon: const Icon(Icons.photo_outlined),
                      label: Text(l10n.companyAddBefore),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final file = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                        );
                        if (file == null) return;
                        setDialogState(() {
                          media = [
                            ...media,
                            CompanyMediaMetadata(
                              id: 'media-${DateTime.now().microsecondsSinceEpoch}',
                              name: file.name,
                              kind: 'image',
                              after: true,
                            ),
                          ];
                        });
                      },
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(l10n.companyAddAfter),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${media.length} ${l10n.companyMediaMetadataNotice}',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.companyCancel),
            ),
            FilledButton(
              onPressed: () async {
                if (title.text.trim().isEmpty ||
                    description.text.trim().isEmpty) {
                  return;
                }
                await _repository.savePortfolio(
                  CompanyPortfolioProject(
                    id:
                        existing?.id ??
                        'portfolio-${DateTime.now().microsecondsSinceEpoch}',
                    companyId: widget.companyId,
                    title: title.text.trim(),
                    category: category.text.trim().isEmpty
                        ? l10n.companyServiceProject
                        : category.text.trim(),
                    location: location.text.trim().isEmpty
                        ? l10n.companyNotSpecified
                        : location.text.trim(),
                    description: description.text.trim(),
                    status: status,
                    media: media,
                    reviewerNote: existing?.reviewerNote ?? '',
                  ),
                );
                if (context.mounted) Navigator.pop(context, true);
              },
              child: Text(l10n.companySave),
            ),
          ],
        ),
      ),
    );
    title.dispose();
    category.dispose();
    description.dispose();
    location.dispose();
    if (saved == true && mounted) _refresh();
  }

  List<CompanyPortfolioStatus> _editableStatuses(
    CompanyPortfolioStatus current,
  ) => switch (current) {
    CompanyPortfolioStatus.published => const [
      CompanyPortfolioStatus.published,
    ],
    CompanyPortfolioStatus.pendingReview => const [
      CompanyPortfolioStatus.pendingReview,
    ],
    CompanyPortfolioStatus.rejected => const [
      CompanyPortfolioStatus.rejected,
      CompanyPortfolioStatus.draft,
    ],
    CompanyPortfolioStatus.draft => const [
      CompanyPortfolioStatus.draft,
      CompanyPortfolioStatus.pendingReview,
    ],
  };
}
