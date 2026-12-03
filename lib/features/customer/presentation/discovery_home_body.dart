import 'package:flutter/material.dart';

import '../data/marketplace_store.dart';
import 'marketplace_tracking.dart';
import 'service_review_screen.dart';
import 'local_provider_rails.dart';
import '../domain/service_coverage.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/demo_account.dart';
import '../../auth/domain/service_catalog.dart';
import '../domain/customer_discovery_models.dart';
import 'customer_explore_screen.dart';
import 'discovery_widgets.dart';
import 'screens/customer_screen_shells.dart'
    show TechnicianProfileScreen, WorkDetailScreen;

class DiscoveryHomeBody extends StatelessWidget {
  const DiscoveryHomeBody({
    super.key,
    required this.categories,
    required this.professionals,
    required this.work,
    required this.location,
    required this.isGuest,
    this.account,
    this.onRequests,
    this.changeLocation,
  });
  final Future<List<ServiceCategory>> categories;
  final Future<List<CustomerProfessional>> professionals;
  final Future<List<WorkShowcaseItem>> work;
  final String? location;
  final bool isGuest;
  final DemoAccount? account;
  final VoidCallback? onRequests;
  final VoidCallback? changeLocation;
  @override
  Widget build(BuildContext c) {
    final l = AppLocalizations.of(c)!;
    void browse({String? category, bool all = false}) => Navigator.push(
      c,
      MaterialPageRoute(
        builder: (_) => CustomerExploreScreen(
          location: location,
          account: account,
          isGuest: isGuest,
          categoryId: category,
          allCategories: all,
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l.serviceCategoriesTitle,
                style: Theme.of(c).textTheme.titleLarge,
              ),
              TextButton(
                onPressed: () => browse(all: true),
                child: Text(l.viewAll),
              ),
            ],
          ),
          FutureBuilder<List<ServiceCategory>>(
            future: categories,
            builder: (c, s) {
              if (s.hasError) return DiscoveryMessage(l.discoverLoadError);
              if (!s.hasData) return const LinearProgressIndicator();
              const ids = [
                'ac-cooling',
                'electrical',
                'plumbing',
                'appliance-repair',
                'civil-construction',
                'it-networking',
              ];
              return DiscoveryCategories(
                items: [
                  for (final id in ids) ...s.data!.where((x) => x.id == id),
                ],
                onSelect: (cat) => browse(category: cat.id),
              );
            },
          ),
          const SizedBox(height: 20),
          LocalProviderRails(
            people: professionals,
            location: location,
            guest: isGuest,
            account: account,
            changeLocation: changeLocation,
          ),
          Text(
            marketText(c, 'Recent work showcase', 'हाल के काम'),
            style: Theme.of(c).textTheme.titleLarge,
          ),
          Text(l.discoverDemo, style: Theme.of(c).textTheme.bodySmall),
          const SizedBox(height: 10),
          FutureBuilder<List<CustomerProfessional>>(
            future: professionals,
            builder: (c, p) => FutureBuilder<List<WorkShowcaseItem>>(
              future: work,
              builder: (c, w) {
                if (w.hasError || p.hasError) {
                  return DiscoveryMessage(l.discoverLoadError);
                }
                if (!p.hasData || !w.hasData) {
                  return const LinearProgressIndicator();
                }
                final items =
                    [
                      for (final person in p.data!)
                        if (person.active &&
                            ServiceArea.resolve(location)?.distance(person) !=
                                null)
                          for (final item
                              in w.data!
                                  .where((w) => w.providerId == person.id)
                                  .take(1))
                            (person, item),
                    ]..sort(
                      (a, b) => (b.$2.completedOn?.millisecondsSinceEpoch ?? 0)
                          .compareTo(
                            a.$2.completedOn?.millisecondsSinceEpoch ?? 0,
                          ),
                    );
                if (items.isEmpty) return DiscoveryMessage(l.discoverNoWork);
                return LayoutBuilder(
                  builder: (c, b) => SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final (person, item) in items.take(8))
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: SizedBox(
                              width: (b.maxWidth * .86).clamp(180, 350),
                              child: _FeaturedProject(
                                person: person,
                                work: item,
                                isGuest: isGuest,
                                location: location,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (onRequests != null && !isGuest)
            MarketRecords(
              builder: (c, s, rows) {
                final pending = rows.where((r) => r.pendingReview);
                if (pending.isEmpty) return const SizedBox.shrink();
                final r = pending.first;
                return Card(
                  child: ListTile(
                    title: Text(
                      marketText(
                        c,
                        'Awaiting your review',
                        'आपकी समीक्षा की प्रतीक्षा',
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Text(r.input.title), ReviewAction(r)],
                    ),
                  ),
                );
              },
            ),
          if (onRequests != null && !isGuest)
            MarketRecords(
              builder: (c, s, rows) {
                final active = rows
                    .where(
                      (r) => ![
                        MarketState.completed,
                        MarketState.cancelled,
                        MarketState.unmatched,
                      ].contains(r.state),
                    )
                    .firstOrNull;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.assignment_outlined),
                  title: Text(active?.input.title ?? l.navMyRequests),
                  subtitle: active == null
                      ? null
                      : Text(stateText(c, active.state)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: active == null
                      ? onRequests
                      : () => Navigator.push(
                          c,
                          MaterialPageRoute(
                            builder: (_) => MarketTracking(active.id),
                          ),
                        ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _FeaturedProject extends StatelessWidget {
  const _FeaturedProject({
    required this.person,
    required this.work,
    required this.isGuest,
    required this.location,
  });
  final CustomerProfessional person;
  final WorkShowcaseItem work;
  final bool isGuest;
  final String? location;
  @override
  Widget build(BuildContext c) {
    final l = AppLocalizations.of(c)!;
    void viewWork() => Navigator.push(
      c,
      MaterialPageRoute(
        builder: (_) =>
            WorkDetailScreen(item: work, isGuest: isGuest, location: location),
      ),
    );
    return Material(
      color: AppColors.subtle,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: viewWork,
            child: AspectRatio(
              aspectRatio: 2.1,
              child: Image.asset(
                work.imageUrl!,
                fit: BoxFit.cover,
                semanticLabel: work.title,
                errorBuilder: (_, _, _) =>
                    const Center(child: Icon(Icons.photo_outlined)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ProviderPortrait(person, size: 40),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            person.name,
                            style: Theme.of(c).textTheme.titleMedium,
                          ),
                          Text(
                            '${person.services.firstOrNull ?? ''} · ${person.experienceYears} ${l.experienceYearsLabel}',
                            style: Theme.of(c).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    SaveProvider(
                      person,
                      key: ValueKey(person.id),
                      isGuest: isGuest,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  Localizations.localeOf(c).languageCode == 'hi'
                      ? work.titleHi ?? work.title
                      : work.title,
                  style: Theme.of(c).textTheme.labelLarge,
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.push(
                        c,
                        MaterialPageRoute(
                          builder: (_) => TechnicianProfileScreen(
                            technicianId: person.id,
                            isGuest: isGuest,
                            location: location,
                          ),
                        ),
                      ),
                      child: Text(l.viewProfileButton),
                    ),
                    TextButton(
                      onPressed: viewWork,
                      child: Text(l.discoverViewWork),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
