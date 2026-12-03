import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/public_profile_models.dart';
import '../data/public_professional_repository.dart';
import 'discovery_widgets.dart';
import 'public_profile_widgets.dart';
import 'marketplace_tracking.dart';
import 'service_review_screen.dart';
import 'professional_service_screens.dart';
import 'professional_portfolio_screens.dart';
import 'professional_reviews_screen.dart';

/// Legacy Customer-facing constructor retained. This is never a provider dashboard.
class TechnicianProfileScreen extends StatelessWidget {
  const TechnicianProfileScreen({
    super.key,
    this.technicianId,
    this.name,
    this.selectedService,
    this.selectedServiceId,
    this.location,
    this.isGuest = false,
    this.repository = const DemoPublicProfessionalRepository(),
  });
  final String? technicianId,
      name,
      selectedService,
      selectedServiceId,
      location;
  final bool isGuest;
  final PublicProfessionalRepository repository;
  ProfileJourney get journey => ProfileJourney(
    isGuest: isGuest,
    location: location,
    selectedService: selectedService,
    selectedServiceId: selectedServiceId,
  );
  @override
  Widget build(BuildContext c) => ProfileRecordPage(
    providerId: technicianId ?? '',
    repository: repository,
    actions: (c, p) => [
      SaveProvider(
        p.identity,
        key: ValueKey('profile-save-${p.identity.id}'),
        isGuest: isGuest,
      ),
      IconButton(
        tooltip: AppLocalizations.of(c)!.p1bShare,
        icon: const Icon(Icons.ios_share_outlined),
        onPressed: () => sharePublicProfile(c, p),
      ),
      PopupMenuButton<String>(
        tooltip: AppLocalizations.of(c)!.p1bReport,
        itemBuilder: (c) => [
          PopupMenuItem(
            value: 'report',
            child: Text(AppLocalizations.of(c)!.p1bReport),
          ),
        ],
        onSelected: (_) =>
            profilePush(c, PublicProfileReportScreen(provider: p)),
      ),
    ],
    bottom: (c, p) => PublicActions(
      primaryLabel: p.isCompany
          ? AppLocalizations.of(c)!.p1bQuote
          : AppLocalizations.of(c)!.requestServiceButton,
      onPrimary: () => _request(c, p, quotation: p.isCompany),
      onChat: () => journey.chat(c, p),
    ),
    content: (c, p) => _body(c, p),
  );
  Future<void> _request(
    BuildContext c,
    PublicProfessionalProfile p, {
    bool quotation = false,
  }) async {
    if (selectedService != null) {
      await journey.request(c, p, quotation: quotation);
      return;
    }
    await profilePush(
      c,
      ProfessionalServicesScreen(
        providerId: p.identity.id,
        repository: repository,
        journey: journey,
        quotation: quotation,
      ),
    );
  }

  Widget _body(BuildContext c, PublicProfessionalProfile p) {
    final l = AppLocalizations.of(c)!;
    final summary = p.reviewSummary;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          key: PageStorageKey('public-profile-${p.identity.id}'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (p.isCompany) ...[
              if (p.coverImage != null) PublicPhoto(p.coverImage, aspect: 3.5),
              const SizedBox(height: 12),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (p.isCompany)
                  _BusinessLogo(p.identity.name)
                else
                  ProviderPortrait(p.identity, size: 64),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.identity.name,
                        key: ValueKey('profile-name-${p.identity.id}'),
                        style: Theme.of(c).textTheme.headlineSmall,
                      ),
                      Text(
                        p.identity.services
                            .map((s) => publicText(c, publicTrade(s)))
                            .join(' · '),
                        style: Theme.of(c).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p.identity.location ?? '',
                        style: Theme.of(c).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(l.p1bDemo, style: Theme.of(c).textTheme.bodySmall),
            VerifiedRatings(p.identity.id),
            ProtectedContact(
              provider: p.identity.id,
              guest: isGuest,
              onPost: () => journey.request(c, p),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => explainPublicVerification(c),
                icon: const Icon(Icons.info_outline, size: 18),
                label: Text(l.p1bNotVerified),
              ),
            ),
            LayoutBuilder(
              builder: (c, b) {
                final metrics = <Widget>[
                  _metric(
                    c,
                    summary.average?.toStringAsFixed(1) ?? '—',
                    '${summary.total} ${l.discoverReviews}',
                  ),
                  _metric(
                    c,
                    '${p.identity.experienceYears ?? 0}',
                    p.isCompany ? l.p1bBusinessYears : l.p1bExperience,
                  ),
                  _metric(c, '${p.projects.length}', l.p1bCompleted),
                  if (p.isCompany) _metric(c, '${p.teamSize}', l.p1bTeam),
                ];
                final scale = MediaQuery.textScalerOf(c).scale(13) / 13;
                final columns = scale > 1.3
                    ? (b.maxWidth / (110 * scale)).floor().clamp(
                        1,
                        metrics.length,
                      )
                    : metrics.length;
                final width = (b.maxWidth - (columns - 1) * 12) / columns;
                return Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    for (final metric in metrics)
                      SizedBox(width: width, child: metric),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                ActionChip(
                  avatar: const Icon(
                    Icons.home_repair_service_outlined,
                    size: 18,
                  ),
                  label: Text(l.p1bServices),
                  onPressed: () => profilePush(
                    c,
                    ProfessionalServicesScreen(
                      providerId: p.identity.id,
                      repository: repository,
                      journey: journey,
                    ),
                  ),
                ),
                ActionChip(
                  avatar: const Icon(Icons.photo_library_outlined, size: 18),
                  label: Text(l.p1bPortfolio),
                  onPressed: () => profilePush(
                    c,
                    ProfessionalPortfolioScreen(
                      providerId: p.identity.id,
                      repository: repository,
                      journey: journey,
                    ),
                  ),
                ),
                ActionChip(
                  avatar: const Icon(Icons.star_outline, size: 18),
                  label: Text(l.p1bReviews),
                  onPressed: () => profilePush(
                    c,
                    ProfessionalReviewsScreen(
                      providerId: p.identity.id,
                      repository: repository,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ProfileSection(
              title: l.p1bAvailability,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(publicText(c, p.availability)),
                  const SizedBox(height: 6),
                  Text(
                    p.identity.location ?? '',
                    style: Theme.of(c).textTheme.labelLarge,
                  ),
                ],
              ),
            ),
            ProfileSection(
              title: l.p1bServices,
              action: l.p1bAllServices,
              onAction: () => profilePush(
                c,
                ProfessionalServicesScreen(
                  providerId: p.identity.id,
                  repository: repository,
                  journey: journey,
                ),
              ),
              child: Column(
                children: [
                  for (final service in p.services.take(2))
                    PublicServiceTile(
                      service: service,
                      onTap: () => profilePush(
                        c,
                        ProfessionalServiceDetailScreen(
                          providerId: p.identity.id,
                          serviceId: service.id,
                          repository: repository,
                          journey: journey,
                        ),
                      ),
                    ),
                  if (p.services.isEmpty) DiscoveryMessage(l.p1bEmptyServices),
                ],
              ),
            ),
            ProfileSection(
              title: l.p1bPortfolio,
              action: l.p1bAllWork,
              onAction: () => profilePush(
                c,
                ProfessionalPortfolioScreen(
                  providerId: p.identity.id,
                  repository: repository,
                  journey: journey,
                ),
              ),
              child: p.projects.isEmpty
                  ? DiscoveryMessage(l.p1bEmptyPortfolio)
                  : _featured(c, p),
            ),
            ProfileSection(
              title: l.p1bAbout,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(publicText(c, p.about)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final skill in p.identity.services)
                        Chip(label: Text(publicText(c, publicTrade(skill)))),
                    ],
                  ),
                ],
              ),
            ),
            if (p.isCompany)
              ProfileSection(
                title: l.p1bBusiness,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProfileFact(
                      l.p1bTeam,
                      p.teamRoles
                          .map((r) => '${r.count} ${publicText(c, r.role)}')
                          .join(' · '),
                      icon: Icons.groups_outlined,
                    ),
                    ProfileFact(
                      l.p1bBranches,
                      p.branches
                          .map((branch) => publicText(c, branch))
                          .join('\n'),
                      icon: Icons.storefront_outlined,
                    ),
                    if (p.services.isNotEmpty)
                      ProfileFact(
                        l.p1bCapabilities,
                        publicText(c, p.services.first.applicability),
                        icon: Icons.apartment_outlined,
                      ),
                    const SizedBox(height: 8),
                    Text(l.p1bGst),
                    Text(
                      l.p1bPublicOnly,
                      style: Theme.of(c).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ProfileSection(
              title: l.p1bLanguages,
              child: Wrap(
                spacing: 8,
                children: [
                  for (final lang in p.languages)
                    Chip(label: Text(publicText(c, lang))),
                ],
              ),
            ),
            ProfileSection(
              title: l.p1bCredentials,
              child: Column(
                children: [
                  for (final credential in p.credentials)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.description_outlined,
                        color: AppColors.brandDark,
                      ),
                      title: Text(publicText(c, credential.title)),
                      subtitle: Text(
                        '${publicText(c, credential.issuer)} · ${credential.year}',
                      ),
                      trailing: const Icon(Icons.info_outline),
                      onTap: () => explainPublicVerification(c),
                    ),
                ],
              ),
            ),
            if (p.services.any((s) => s.amcEligible))
              ProfileSection(title: l.p1bAmc, child: Text(l.p1bAmcBody)),
            ProfileSection(
              title: l.p1bWarranty,
              child: Text(
                p.services.isEmpty
                    ? l.p1bPriceNote
                    : publicText(
                        c,
                        p.services
                            .firstWhere(
                              (s) =>
                                  s.priceBasis != PublicPriceBasis.inspection,
                              orElse: () => p.services.first,
                            )
                            .warranty,
                      ),
              ),
            ),
            ProfileSection(
              title: l.p1bReviews,
              action: l.viewAll,
              onAction: () => profilePush(
                c,
                ProfessionalReviewsScreen(
                  providerId: p.identity.id,
                  repository: repository,
                ),
              ),
              child: p.reviews.isEmpty
                  ? DiscoveryMessage(l.p1bNoReviews)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '★ ${summary.average!.toStringAsFixed(1)} · ${summary.total} ${l.discoverReviews}',
                          style: Theme.of(c).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        PublicReviewCard(
                          review: p.filteredReviews().first,
                          profile: p,
                        ),
                      ],
                    ),
            ),
            if (p.isCompany)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  icon: const Icon(Icons.add_task),
                  onPressed: () => _request(c, p),
                  label: Text(l.requestServiceButton),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _featured(BuildContext c, PublicProfessionalProfile p) =>
      LayoutBuilder(
        builder: (c, b) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final project in p.projects.take(4))
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: SizedBox(
                    width: (b.maxWidth * .82).clamp(180, 340),
                    child: PublicProjectCard(
                      project: project,
                      onTap: () => profilePush(
                        c,
                        ProfessionalProjectScreen(
                          providerId: p.identity.id,
                          projectId: project.id,
                          repository: repository,
                          journey: journey,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
  Widget _metric(BuildContext c, String value, String label) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: Theme.of(c).textTheme.titleLarge),
      Text(label, style: Theme.of(c).textTheme.bodySmall),
    ],
  );
}

class _BusinessLogo extends StatelessWidget {
  const _BusinessLogo(this.name);
  final String name;
  @override
  Widget build(BuildContext c) => Semantics(
    label: name,
    child: Container(
      width: 64,
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.brandDark,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        name.split(' ').take(2).map((s) => s.characters.first).join(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
