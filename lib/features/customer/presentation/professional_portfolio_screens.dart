import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/public_profile_models.dart';
import '../domain/customer_discovery_models.dart';
import '../data/public_professional_repository.dart';
import 'public_profile_widgets.dart';
import 'discovery_widgets.dart';
import 'professional_service_screens.dart';
import 'professional_reviews_screen.dart';

class PublicProjectCard extends StatelessWidget {
  const PublicProjectCard({
    super.key,
    required this.project,
    required this.onTap,
  });
  final PublicProject project;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext c) => Material(
    color: AppColors.subtle,
    borderRadius: BorderRadius.circular(12),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      key: ValueKey('project-${project.id}'),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PublicPhoto(project.images.firstOrNull, onTap: onTap),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  publicText(c, project.title),
                  style: Theme.of(c).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  '${project.locality} · ${profileDate(c, project.completedOn)}',
                  style: Theme.of(c).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class ProfessionalPortfolioScreen extends StatelessWidget {
  const ProfessionalPortfolioScreen({
    super.key,
    required this.providerId,
    this.repository = const DemoPublicProfessionalRepository(),
    this.journey = const ProfileJourney(),
  });
  final String providerId;
  final PublicProfessionalRepository repository;
  final ProfileJourney journey;
  @override
  Widget build(BuildContext c) {
    final l = AppLocalizations.of(c)!;
    return ProfileRecordPage(
      providerId: providerId,
      repository: repository,
      title: l.p1bPortfolio,
      content: (c, p) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(p.identity.name, style: Theme.of(c).textTheme.titleLarge),
          Text(l.p1bDemo, style: Theme.of(c).textTheme.bodySmall),
          const SizedBox(height: 16),
          if (p.projects.isEmpty)
            DiscoveryMessage(l.p1bEmptyPortfolio)
          else
            LayoutBuilder(
              builder: (c, b) {
                final columns =
                    b.maxWidth < 340 ||
                        MediaQuery.textScalerOf(c).scale(14) > 20
                    ? 1
                    : 2;
                final width = (b.maxWidth - (columns - 1) * 12) / columns;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final project in p.projects)
                      SizedBox(
                        width: width,
                        child: PublicProjectCard(
                          project: project,
                          onTap: () => profilePush(
                            c,
                            ProfessionalProjectScreen(
                              providerId: providerId,
                              projectId: project.id,
                              repository: repository,
                              journey: journey,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class ProfessionalProjectScreen extends StatelessWidget {
  const ProfessionalProjectScreen({
    super.key,
    required this.providerId,
    required this.projectId,
    this.repository = const DemoPublicProfessionalRepository(),
    this.journey = const ProfileJourney(),
  });
  final String providerId, projectId;
  final PublicProfessionalRepository repository;
  final ProfileJourney journey;
  @override
  Widget build(BuildContext c) {
    final l = AppLocalizations.of(c)!;
    return ProfileRecordPage(
      providerId: providerId,
      repository: repository,
      title: l.p1bProject,
      bottom: (c, p) {
        final project = p.project(projectId);
        final service = project == null ? null : p.service(project.serviceId);
        return service == null
            ? const SizedBox.shrink()
            : PublicActions(
                primaryLabel: service.priceBasis == PublicPriceBasis.quotation
                    ? l.p1bQuote
                    : l.requestServiceButton,
                onPrimary: () => journey.request(
                  c,
                  p,
                  service: service,
                  quotation: service.priceBasis == PublicPriceBasis.quotation,
                ),
                onChat: () => journey.chat(c, p),
              );
      },
      content: (c, p) {
        final project = p.project(projectId);
        if (project == null) {
          return Center(child: DiscoveryMessage(l.p1bUnavailable));
        }
        final feedback = p.reviews.where((r) => r.projectId == project.id);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            PublicPhoto(
              project.images.firstOrNull,
              onTap: project.images.isEmpty
                  ? null
                  : () => profilePush(
                      c,
                      PublicImageViewer(
                        images: project.images,
                        title: publicText(c, project.title),
                      ),
                    ),
            ),
            if (project.images.length > 1)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < project.images.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: SizedBox(
                            width: 88,
                            child: PublicPhoto(
                              project.images[i],
                              aspect: 1,
                              onTap: () => profilePush(
                                c,
                                PublicImageViewer(
                                  images: project.images,
                                  title: publicText(c, project.title),
                                  initialIndex: i,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              publicText(c, project.title),
              key: ValueKey('project-title-${project.id}'),
              style: Theme.of(c).textTheme.headlineSmall,
            ),
            Text(p.identity.name),
            Text(l.p1bDemo, style: Theme.of(c).textTheme.bodySmall),
            const SizedBox(height: 12),
            Text(publicText(c, project.description)),
            ProfileFact(
              l.p1bCompletion,
              profileDate(c, project.completedOn),
              icon: Icons.event_available_outlined,
            ),
            ProfileFact(
              l.p1bLocation,
              project.locality,
              icon: Icons.location_on_outlined,
            ),
            ProfileFact(
              l.p1bDuration,
              publicText(c, project.duration),
              icon: Icons.schedule_outlined,
            ),
            ProfileFact(
              l.p1bEquipment,
              publicText(c, project.equipment),
              icon: Icons.handyman_outlined,
            ),
            const SizedBox(height: 12),
            ProfileSection(
              title: l.p1bHighlights,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final highlight in project.highlights)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text('• ${publicText(c, highlight)}'),
                    ),
                ],
              ),
            ),
            ProfileSection(
              title: l.p1bBeforeAfter,
              child: project.hasComparison
                  ? Wrap(
                      spacing: 8,
                      children: [
                        for (final entry in [
                          (l.p1bBefore, project.beforeImage!),
                          (l.p1bAfter, project.afterImage!),
                        ])
                          TextButton.icon(
                            icon: const Icon(Icons.compare_outlined),
                            onPressed: () => profilePush(
                              c,
                              PublicImageViewer(
                                images: [
                                  project.beforeImage!,
                                  project.afterImage!,
                                ],
                                initialIndex: entry.$1 == l.p1bBefore ? 0 : 1,
                                title: l.p1bBeforeAfter,
                              ),
                            ),
                            label: Text(entry.$1),
                          ),
                      ],
                    )
                  : Text(l.p1bNoPair, style: Theme.of(c).textTheme.bodySmall),
            ),
            ProfileSection(
              title: l.p1bRelated,
              child: PublicServiceTile(
                service: p.service(project.serviceId)!,
                onTap: () => profilePush(
                  c,
                  ProfessionalServiceDetailScreen(
                    providerId: providerId,
                    serviceId: project.serviceId,
                    repository: repository,
                    journey: journey,
                  ),
                ),
              ),
            ),
            ProfileSection(
              title: l.p1bFeedback,
              child: feedback.isEmpty
                  ? Text(l.p1bNoReviews)
                  : Column(
                      children: [
                        for (final review in feedback)
                          PublicReviewCard(review: review, profile: p),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}

/// Compatibility entry from Phase 1A showcase cards. Resolve by IDs, not names.
class WorkDetailScreen extends StatelessWidget {
  const WorkDetailScreen({
    super.key,
    required this.item,
    this.isGuest = false,
    this.location,
  });
  final WorkShowcaseItem item;
  final bool isGuest;
  final String? location;
  @override
  Widget build(BuildContext c) => ProfessionalProjectScreen(
    providerId: item.providerId ?? '',
    projectId: item.id,
    journey: ProfileJourney(isGuest: isGuest, location: location),
  );
}

class PublicImageViewer extends StatefulWidget {
  const PublicImageViewer({
    super.key,
    required this.images,
    required this.title,
    this.initialIndex = 0,
  });
  final List<String> images;
  final String title;
  final int initialIndex;
  @override
  State<PublicImageViewer> createState() => _ViewerState();
}

class _ViewerState extends State<PublicImageViewer> {
  late int index = widget.images.isEmpty
      ? 0
      : widget.initialIndex.clamp(0, widget.images.length - 1);
  late final page = PageController(initialPage: index);
  @override
  void dispose() {
    page.dispose();
    super.dispose();
  }

  void move(int target) {
    if (MediaQuery.disableAnimationsOf(context)) {
      page.jumpToPage(target);
    } else {
      page.animateToPage(
        target,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext c) {
    final l = AppLocalizations.of(c)!;
    return Scaffold(
      backgroundColor: AppColors.textPrimary,
      appBar: AppBar(title: Text(widget.title)),
      body: widget.images.isEmpty
          ? Center(
              child: Text(
                l.p1bPhotoUnavailable,
                style: const TextStyle(color: Colors.white),
              ),
            )
          : PageView.builder(
              controller: page,
              onPageChanged: (value) => setState(() => index = value),
              itemCount: widget.images.length,
              itemBuilder: (c, i) => InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(
                  child: Image.asset(
                    widget.images[i],
                    fit: BoxFit.contain,
                    semanticLabel: '${l.p1bPhotos} ${i + 1}',
                    errorBuilder: (_, _, _) => Text(
                      l.p1bPhotoUnavailable,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              tooltip: MaterialLocalizations.of(c).previousPageTooltip,
              color: Colors.white,
              onPressed: index > 0 ? () => move(index - 1) : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Text(
              '${widget.images.isEmpty ? 0 : index + 1} / ${widget.images.length}',
              style: const TextStyle(color: Colors.white),
            ),
            IconButton(
              tooltip: MaterialLocalizations.of(c).nextPageTooltip,
              color: Colors.white,
              onPressed: index < widget.images.length - 1
                  ? () => move(index + 1)
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ),
    );
  }
}
