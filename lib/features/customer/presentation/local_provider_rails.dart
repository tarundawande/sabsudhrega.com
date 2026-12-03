import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../data/marketplace_store.dart';
import '../domain/customer_discovery_models.dart';
import '../domain/service_coverage.dart';
import '../domain/public_profile_models.dart';
import 'customer_explore_screen.dart';
import 'discovery_widgets.dart';
import 'marketplace_tracking.dart';
import 'professional_profile_screen.dart';
import 'request_service_screen.dart';
import '../../auth/domain/demo_account.dart';

class LocalProviderRails extends StatefulWidget {
  const LocalProviderRails({
    super.key,
    required this.people,
    required this.location,
    required this.guest,
    this.account,
    this.changeLocation,
  });
  final Future<List<CustomerProfessional>> people;
  final String? location;
  final bool guest;
  final DemoAccount? account;
  final VoidCallback? changeLocation;
  @override
  State<LocalProviderRails> createState() => _RailsState();
}

class _RailsState extends State<LocalProviderRails> {
  late Future<List<CustomerProfessional>> rated;
  void load() => rated = widget.people.then(MarketplaceStore.discoveryRatings);
  void refresh() => setState(load);
  @override
  void initState() {
    super.initState();
    load();
    MarketplaceStore.reviewChanges.addListener(refresh);
  }

  @override
  void didUpdateWidget(LocalProviderRails old) {
    super.didUpdateWidget(old);
    if (old.people != widget.people) load();
  }

  @override
  void dispose() {
    MarketplaceStore.reviewChanges.removeListener(refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    String t(String en, String hi) => marketText(c, en, hi);
    final l = AppLocalizations.of(c)!;
    return FutureBuilder<List<CustomerProfessional>>(
      future: rated,
      builder: (c, s) {
        if (s.hasError) {
          return DiscoveryMessage(
            l.discoverLoadError,
            action: l.discoverRetry,
            onAction: refresh,
          );
        }
        if (!s.hasData) return const LinearProgressIndicator();
        final local = const OrganicPolicy().ranked(s.data!, widget.location);
        final area = ServiceArea.resolve(widget.location);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final type in ProfessionalAccountType.values) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      type == ProfessionalAccountType.individualTechnician
                          ? t(
                              'Top individual professionals near you',
                              'आपके पास शीर्ष स्वतंत्र तकनीशियन',
                            )
                          : t(
                              'Top service companies near you',
                              'आपके पास शीर्ष सेवा कंपनियाँ',
                            ),
                      style: Theme.of(c).textTheme.titleMedium,
                    ),
                  ),
                  TextButton(
                    key: ValueKey('all-${type.name}'),
                    onPressed: () => Navigator.push(
                      c,
                      MaterialPageRoute(
                        builder: (_) => CustomerExploreScreen(
                          resultsOnly: true,
                          providerType: type,
                          location: widget.location,
                          isGuest: widget.guest,
                          account: widget.account,
                        ),
                      ),
                    ),
                    child: Text(l.viewAll),
                  ),
                ],
              ),
              if (!local.any((p) => p.accountType == type))
                Text(
                  t(
                    'No eligible providers for this location.',
                    'इस स्थान के लिए पात्र पेशेवर नहीं मिले।',
                  ),
                )
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final p
                          in local.where((p) => p.accountType == type).take(6))
                        SizedBox(
                          width: (MediaQuery.sizeOf(c).width * .77).clamp(
                            210,
                            310,
                          ),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      ProviderPortrait(p, size: 42),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          p.name,
                                          style: Theme.of(c)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    p.services
                                        .take(
                                          type ==
                                                  ProfessionalAccountType
                                                      .serviceProviderCompany
                                              ? 3
                                              : 1,
                                        )
                                        .map(
                                          (v) => publicTrade(v).text(
                                            Localizations.localeOf(c)
                                                .languageCode,
                                          ),
                                        )
                                        .join(' · '),
                                  ),
                                  Text(
                                    '★ ${p.rating?.toStringAsFixed(1) ?? '—'} · ${p.reviewCount ?? 0} ${t('verified reviews', 'सत्यापित समीक्षाएँ')}',
                                  ),
                                  Text(
                                    '${p.experienceYears ?? 0} ${l.experienceYearsLabel} · ${p.available ? t('Available', 'उपलब्ध') : t('Busy today', 'आज व्यस्त')}',
                                  ),
                                  if (type ==
                                      ProfessionalAccountType
                                          .serviceProviderCompany)
                                    Text(
                                      '${p.teamSize ?? 0} ${t('team members', 'टीम सदस्य')} · ${t('Serves', 'सेवा क्षेत्र')}: ${p.branchDistances.keys.join(', ')}',
                                    )
                                  else
                                    Text(
                                      '≈ ${area!.distance(p)!.toStringAsFixed(1)} ${t('km (demo)', 'किमी (डेमो)')}',
                                    ),
                                  Text(
                                    t(
                                      'Sample profile · not verified',
                                      'नमूना प्रोफ़ाइल · असत्यापित',
                                    ),
                                    style: Theme.of(c).textTheme.bodySmall,
                                  ),
                                  TextButton(
                                    key: ValueKey('local-${p.id}'),
                                    onPressed: () => Navigator.push(
                                      c,
                                      MaterialPageRoute(
                                        builder: (_) => TechnicianProfileScreen(
                                          technicianId: p.id,
                                          isGuest: widget.guest,
                                          location: widget.location,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      type ==
                                              ProfessionalAccountType
                                                  .serviceProviderCompany
                                          ? t('View Company', 'कंपनी देखें')
                                          : l.viewProfileButton,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
            ],
            if (local.isEmpty)
              Wrap(
                children: [
                  if (widget.changeLocation != null)
                    TextButton(
                      onPressed: widget.changeLocation,
                      child: Text(t('Change location', 'स्थान बदलें')),
                    ),
                  TextButton(
                    onPressed: () async {
                      if (await discoveryAccess(c, widget.guest) && c.mounted) {
                        Navigator.push(
                          c,
                          MaterialPageRoute(
                            builder: (_) => RequestServiceScreen(
                              initialAddress: widget.location,
                            ),
                          ),
                        );
                      }
                    },
                    child: Text(
                      t('Post open requirement', 'खुली ज़रूरत पोस्ट करें'),
                    ),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}
