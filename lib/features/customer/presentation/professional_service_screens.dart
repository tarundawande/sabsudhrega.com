import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/public_profile_models.dart';
import '../data/public_professional_repository.dart';
import 'discovery_widgets.dart';
import 'public_profile_widgets.dart';

class PublicServiceTile extends StatelessWidget {
  const PublicServiceTile({
    super.key,
    required this.service,
    required this.onTap,
  });
  final PublicService service;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext c) => Column(
    children: [
      ListTile(
        key: ValueKey('public-service-${service.id}'),
        contentPadding: const EdgeInsets.symmetric(vertical: 4),
        leading: const Icon(
          Icons.home_repair_service_outlined,
          color: AppColors.brandDark,
        ),
        title: Text(publicText(c, service.title)),
        subtitle: Text(publicPrice(c, service)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
      const Divider(),
    ],
  );
}

class ProfessionalServicesScreen extends StatelessWidget {
  const ProfessionalServicesScreen({
    super.key,
    required this.providerId,
    this.repository = const DemoPublicProfessionalRepository(),
    this.journey = const ProfileJourney(),
    this.quotation = false,
  });
  final String providerId;
  final PublicProfessionalRepository repository;
  final ProfileJourney journey;
  final bool quotation;
  @override
  Widget build(BuildContext c) {
    final l = AppLocalizations.of(c)!;
    return ProfileRecordPage(
      providerId: providerId,
      repository: repository,
      title: l.p1bServices,
      content: (c, p) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(p.identity.name, style: Theme.of(c).textTheme.titleLarge),
          Text(l.p1bPriceNote),
          const SizedBox(height: 12),
          if (journey.selectedService != null)
            ListTile(
              title: Text(journey.selectedService!),
              subtitle: Text(l.p1bContinueSelected),
              trailing: const Icon(Icons.arrow_forward),
              onTap: () => journey.request(c, p, quotation: quotation),
            ),
          if (p.services.isEmpty) DiscoveryMessage(l.p1bEmptyServices),
          for (final service in p.services)
            PublicServiceTile(
              service: service,
              onTap: () => profilePush(
                c,
                ProfessionalServiceDetailScreen(
                  providerId: providerId,
                  serviceId: service.id,
                  repository: repository,
                  journey: journey,
                  quotation: quotation,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ProfessionalServiceDetailScreen extends StatelessWidget {
  const ProfessionalServiceDetailScreen({
    super.key,
    required this.providerId,
    required this.serviceId,
    this.repository = const DemoPublicProfessionalRepository(),
    this.journey = const ProfileJourney(),
    this.quotation = false,
  });
  final String providerId, serviceId;
  final PublicProfessionalRepository repository;
  final ProfileJourney journey;
  final bool quotation;
  @override
  Widget build(BuildContext c) {
    final l = AppLocalizations.of(c)!;
    bool quote(PublicService s) =>
        quotation || s.priceBasis == PublicPriceBasis.quotation;
    return ProfileRecordPage(
      providerId: providerId,
      repository: repository,
      title: l.p1bService,
      bottom: (c, p) {
        final s = p.service(serviceId);
        return s == null
            ? const SizedBox.shrink()
            : PublicActions(
                primaryLabel: quote(s) ? l.p1bQuote : l.requestServiceButton,
                onPrimary: () =>
                    journey.request(c, p, service: s, quotation: quote(s)),
                onChat: () => journey.chat(c, p),
              );
      },
      content: (c, p) {
        final s = p.service(serviceId);
        if (s == null) return Center(child: DiscoveryMessage(l.p1bUnavailable));
        final fee = s.visitFeeInr == null
            ? l.p1bConfirmFee
            : s.visitFeeInr == 0
            ? l.p1bNoExtraVisit
            : '₹${s.visitFeeInr} · ${l.p1bPriceNote}';
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              publicText(c, s.title),
              key: ValueKey('service-title-${s.id}'),
              style: Theme.of(c).textTheme.headlineSmall,
            ),
            Text(p.identity.name),
            const SizedBox(height: 10),
            Text(publicPrice(c, s), style: Theme.of(c).textTheme.titleLarge),
            Text(l.p1bPriceNote, style: Theme.of(c).textTheme.bodySmall),
            const SizedBox(height: 16),
            Text(publicText(c, s.description)),
            const SizedBox(height: 16),
            ProfileSection(
              title: l.p1bScope,
              child: Text(publicText(c, s.scope)),
            ),
            ProfileSection(
              title: l.p1bIncluded,
              child: _bullets(c, s.inclusions),
            ),
            ProfileSection(
              title: l.p1bExcluded,
              child: _bullets(c, s.exclusions),
            ),
            ProfileFact(
              l.p1bDuration,
              s.minutes == null
                  ? l.p1bQuotation
                  : publicText(
                      c,
                      PublicCopy('${s.minutes} minutes', '${s.minutes} मिनट'),
                    ),
              icon: Icons.schedule_outlined,
            ),
            ProfileFact(l.p1bVisitFee, fee, icon: Icons.receipt_long_outlined),
            ProfileFact(
              l.p1bApplies,
              publicText(c, s.applicability),
              icon: Icons.home_work_outlined,
            ),
            ProfileFact(
              l.p1bWarranty,
              publicText(c, s.warranty),
              icon: Icons.shield_outlined,
            ),
            if (s.amcEligible)
              ProfileFact(
                l.p1bAmc,
                l.p1bEligible,
                icon: Icons.event_repeat_outlined,
              ),
            const SizedBox(height: 12),
            Text(l.p1bRequestNotice, style: Theme.of(c).textTheme.bodySmall),
            if (p.isCompany && !quote(s))
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () =>
                      journey.request(c, p, service: s, quotation: true),
                  child: Text(l.p1bQuote),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _bullets(BuildContext c, List<PublicCopy> copies) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final copy in copies)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text('• ${publicText(c, copy)}'),
        ),
    ],
  );
}
