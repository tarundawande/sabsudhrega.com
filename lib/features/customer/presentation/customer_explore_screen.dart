import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/demo_account.dart';
import '../../auth/domain/service_catalog.dart';
import '../../auth/domain/service_catalog_repository.dart';
import '../data/customer_discovery_repository.dart';
import '../domain/customer_discovery_models.dart';
import '../domain/discovery_index.dart';
import '../domain/service_coverage.dart';
import '../data/marketplace_store.dart';
import '../domain/discovery_search.dart';
import 'discovery_widgets.dart';
import 'request_service_screen.dart';
import 'screens/customer_screen_shells.dart' show TechnicianProfileScreen;

class CustomerExploreScreen extends StatefulWidget {
  const CustomerExploreScreen({
    super.key,
    this.isGuest = false,
    this.account,
    this.location,
    this.categoryId,
    this.serviceId,
    this.initialQuery = '',
    this.resultsOnly = false,
    this.providerType,
    this.allCategories = false,
    this.discoveryRepository = const DemoCustomerDiscoveryRepository(),
    this.catalogRepository = const LocalDemoServiceCatalogRepository(),
  });
  final bool isGuest, resultsOnly, allCategories;
  final ProfessionalAccountType? providerType;
  final CustomerDiscoveryRepository discoveryRepository;
  final ServiceCatalogRepository catalogRepository;
  final DemoAccount? account;
  final String? location, categoryId, serviceId;
  final String initialQuery;
  @override
  State<CustomerExploreScreen> createState() => _ExploreState();
}

typedef _Inventory = ({
  List<ServiceCategory> categories,
  List<CustomerProfessional> people,
});

class _ExploreState extends State<CustomerExploreScreen> {
  late Future<_Inventory> future = load();
  Future<_Inventory> load() async => (
    categories: await widget.catalogRepository.loadCategories(),
    people: await MarketplaceStore.discoveryRatings(
      await widget.discoveryRepository.loadRecommendedProfessionals(),
    ),
  );
  late final input = TextEditingController(text: widget.initialQuery);
  late String query = widget.initialQuery;
  final scroll = ScrollController();
  final searchFocus = FocusNode();
  void dismissSearch() {
    searchFocus.unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
  }

  List<String> recent = [];
  int visit = 0;
  String get recentKey =>
      'discovery_recent_${widget.account?.id ?? (widget.isGuest ? 'guest' : 'demo')}';
  ProfessionalAccountType? type;
  bool local = false, experienced = false, topRated = false;
  DiscoverySort sort = DiscoverySort.local;
  @override
  void initState() {
    super.initState();
    MarketplaceStore.reviewChanges.addListener(refreshReviews);
    restore();
  }

  Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted) {
        setState(() => recent = prefs.getStringList(recentKey) ?? []);
        if (widget.initialQuery.trim().isNotEmpty) {
          await remember(widget.initialQuery);
        }
      }
    } catch (_) {
      /* Recents are optional. */
    }
  }

  void refreshReviews() => setState(() => future = load());

  Future<void> remember(String value) async {
    final term = value.trim();
    if (term.isEmpty) return;
    final next = [
      term,
      ...recent.where((v) => v.toLowerCase() != term.toLowerCase()),
    ].take(6).toList();
    setState(() => recent = next);
    try {
      await (await SharedPreferences.getInstance()).setStringList(
        recentKey,
        next,
      );
    } catch (_) {
      /* Retain this session's history. */
    }
  }

  @override
  void dispose() {
    MarketplaceStore.reviewChanges.removeListener(refreshReviews);
    input.dispose();
    scroll.dispose();
    searchFocus.dispose();
    super.dispose();
  }

  void search(String q) {
    input.value = TextEditingValue(
      text: q,
      selection: TextSelection.collapsed(offset: q.length),
    );
    setState(() => query = q);
  }

  void open(
    ServiceCategory category, {
    ServiceSubcategory? service,
    bool results = false,
  }) {
    dismissSearch();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerExploreScreen(
          categoryId: category.id,
          serviceId: service?.id,
          initialQuery: query.trim(),
          resultsOnly: results || service != null,
          location: widget.location,
          isGuest: widget.isGuest,
          account: widget.account,
        ),
      ),
    );
  }

  String sortName(DiscoverySort s, AppLocalizations l) => switch (s) {
    DiscoverySort.local => l.discoverRelevant,
    DiscoverySort.rating => l.discoverRating,
    DiscoverySort.experience => l.discoverExperience,
  };
  Future<void> filters() async {
    dismissSearch();
    final l = AppLocalizations.of(context)!;
    var t = type;
    var near = local;
    var exp = experienced;
    var rated = topRated;
    var order = sort;
    final apply = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (d) => StatefulBuilder(
        builder: (d, rebuild) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.filtersTitle, style: Theme.of(d).textTheme.titleLarge),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final item
                        in widget.providerType != null
                            ? [widget.providerType]
                            : <ProfessionalAccountType?>[
                                null,
                                ...ProfessionalAccountType.values,
                              ])
                      ChoiceChip(
                        label: Text(
                          item == null
                              ? l.filterAll
                              : item ==
                                    ProfessionalAccountType
                                        .serviceProviderCompany
                              ? l.filterCompany
                              : l.filterIndividual,
                        ),
                        selected: t == item,
                        onSelected: (_) => rebuild(() => t = item),
                      ),
                  ],
                ),
                CheckboxListTile(
                  title: Text(l.discoverLocal),
                  subtitle: Text(widget.location ?? l.discoverAnyCity),
                  value: near,
                  onChanged: widget.location == null
                      ? null
                      : (v) => rebuild(() => near = v!),
                ),
                CheckboxListTile(
                  title: const Text('★ 4.5+'),
                  value: rated,
                  onChanged: (v) => rebuild(() => rated = v!),
                ),
                CheckboxListTile(
                  title: Text('5+ ${l.experienceYearsLabel}'),
                  value: exp,
                  onChanged: (v) => rebuild(() => exp = v!),
                ),
                Text(l.discoverSort),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final s in DiscoverySort.values)
                      ChoiceChip(
                        label: Text(sortName(s, l)),
                        selected: s == order,
                        onSelected: (_) => rebuild(() => order = s),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  children: [
                    FilledButton(
                      onPressed: () => Navigator.pop(d, true),
                      child: Text(l.discoverResults),
                    ),
                    TextButton(
                      onPressed: () => rebuild(() {
                        t = null;
                        near = exp = rated = false;
                        order = DiscoverySort.local;
                      }),
                      child: Text(l.discoverClear),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (mounted && apply == true) {
      setState(() {
        type = t;
        local = near;
        experienced = exp;
        topRated = rated;
        sort = order;
      });
    }
  }

  @override
  Widget build(BuildContext c) {
    final l = AppLocalizations.of(c)!;
    final lang = Localizations.localeOf(c).languageCode;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.providerType != null
              ? (widget.providerType ==
                        ProfessionalAccountType.serviceProviderCompany
                    ? l.filterCompany
                    : l.filterIndividual)
              : widget.allCategories
              ? l.discoverViewAll
              : widget.resultsOnly
              ? l.discoverResults
              : l.exploreServicesTitle,
        ),
      ),
      body: FutureBuilder<_Inventory>(
        future: future,
        builder: (c, snap) {
          if (snap.hasError) {
            return DiscoveryMessage(
              l.discoverLoadError,
              action: l.discoverRetry,
              onAction: () => setState(() {
                future = load();
              }),
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snap.data!;
          final category = data.categories
              .where((x) => x.id == widget.categoryId)
              .firstOrNull;
          final service = category?.subcategories
              .where((s) => s.id == widget.serviceId)
              .firstOrNull;
          if ((widget.categoryId != null && category == null) ||
              (widget.serviceId != null && service == null)) {
            return DiscoveryMessage(l.noCategoryFoundTitle);
          }
          final q = query.trim();
          final people = discoveryResults(
            people: const OrganicPolicy().ranked(data.people, widget.location),
            catalog: data.categories,
            category: category,
            service: service,
            location: widget.location,
            query: q,
            type: widget.providerType ?? type,
            localOnly: local,
            experienced: experienced,
            topRated: topRated,
            sort: sort,
          );
          final scope = category == null ? data.categories : [category];
          final cats =
              scope
                  .where((cat) => q.isEmpty || categorySearchScore(q, cat) > 0)
                  .toList()
                ..sort(
                  (a, b) => categorySearchScore(
                    q,
                    b,
                  ).compareTo(categorySearchScore(q, a)),
                );
          final tasks = q.isEmpty
              ? [
                  for (final cat in scope)
                    for (final s in cat.subcategories) (cat, s),
                ]
              : [
                  for (final item in serviceSuggestions(scope, q))
                    if (item.service != null) (item.category, item.service!),
                ];
          Widget heading(String title) => Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: Text(title, style: Theme.of(c).textTheme.titleMedium),
          );
          final active = [
            if (type != null)
              type == ProfessionalAccountType.serviceProviderCompany
                  ? l.filterCompany
                  : l.filterIndividual,
            if (local) l.discoverLocal,
            if (experienced) '5+ ${l.experienceYearsLabel}',
            if (topRated) '★ 4.5+',
            if (sort != DiscoverySort.local) sortName(sort, l),
          ];
          final widgets = <Widget>[
            if (widget.location != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: AppColors.brandDark,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        widget.location!,
                        style: Theme.of(c).textTheme.labelLarge,
                      ),
                    ),
                  ],
                ),
              ),
            if (category != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  [
                    category.localized(lang),
                    if (service != null) service.localized(lang),
                  ].join('  ›  '),
                  key: const ValueKey('selection'),
                  style: Theme.of(c).textTheme.titleMedium,
                ),
              ),
            TextField(
              key: const ValueKey('discovery-search'),
              controller: input,
              focusNode: searchFocus,
              onTapOutside: (_) => dismissSearch(),
              textInputAction: TextInputAction.search,
              onChanged: (q) => setState(() => query = q),
              onSubmitted: (value) {
                dismissSearch();
                remember(value);
              },
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l.exploreSearchHint,
                suffixIcon: q.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l.discoverClear,
                        onPressed: () => search(''),
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
            if (recent.isNotEmpty && q.isEmpty && !widget.resultsOnly) ...[
              heading(l.discoverRecent),
              Wrap(
                spacing: 8,
                children: [
                  for (final r in recent)
                    ActionChip(label: Text(r), onPressed: () => search(r)),
                  IconButton(
                    tooltip: l.discoverClear,
                    icon: const Icon(Icons.clear_all),
                    onPressed: () async {
                      setState(() => recent = []);
                      await (await SharedPreferences.getInstance()).remove(
                        recentKey,
                      );
                    },
                  ),
                ],
              ),
            ],
            if (!widget.resultsOnly && category == null && cats.isNotEmpty) ...[
              heading(l.discoverViewAll),
              if (widget.allCategories)
                DiscoveryCategories(
                  items: cats,
                  onSelect: (cat) {
                    remember(q);
                    open(cat);
                  },
                )
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final cat in cats)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ActionChip(
                            key: ValueKey('category-${cat.id}'),
                            avatar: Icon(tradeIcon(cat.id), size: 18),
                            label: Text(cat.localized(lang)),
                            onPressed: () {
                              remember(q);
                              open(cat);
                            },
                          ),
                        ),
                    ],
                  ),
                ),
            ],
            if (!widget.resultsOnly &&
                !widget.allCategories &&
                tasks.isNotEmpty) ...[
              heading(q.isEmpty ? l.discoverBrowse : l.discoverSuggestions),
              for (final pair
                  in category != null || q.isNotEmpty
                      ? tasks
                      : [
                          for (final cat in data.categories.take(3))
                            (cat, cat.subcategories.first),
                        ])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  key: ValueKey('service-${pair.$2.id}'),
                  leading: Icon(
                    tradeIcon(pair.$1.id),
                    color: AppColors.brandDark,
                  ),
                  title: Text(pair.$2.localized(lang)),
                  subtitle: category == null
                      ? Text(pair.$1.localized(lang))
                      : null,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    remember(q);
                    open(pair.$1, service: pair.$2);
                  },
                ),
            ],
            if (category != null && !widget.resultsOnly)
              FilledButton.tonal(
                onPressed: () => open(category, results: true),
                child: Text(l.viewProfessionalsButton),
              ),
            if (!widget.allCategories) ...[
              heading('${l.discoverResults} · ${people.length}'),
              Text(l.discoverDemo, style: Theme.of(c).textTheme.bodySmall),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: filters,
                    icon: const Icon(Icons.tune, size: 18),
                    label: Text(l.filtersTitle),
                  ),
                  Text(active.isEmpty ? sortName(sort, l) : active.join(' · ')),
                ],
              ),
              if (people.isEmpty)
                DiscoveryMessage(
                  l.discoverEmpty,
                  action: l.discoverClear,
                  onAction: () {
                    search('');
                    setState(() {
                      local = experienced = topRated = false;
                      type = null;
                      sort = DiscoverySort.local;
                    });
                  },
                ),
              if (service != null || people.isEmpty)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    icon: const Icon(Icons.post_add),
                    label: Text(l.requestServiceButton),
                    onPressed: () async {
                      if (!await discoveryAccess(c, widget.isGuest) ||
                          !c.mounted) {
                        return;
                      }
                      await Navigator.push(
                        c,
                        MaterialPageRoute(
                          builder: (_) => RequestServiceScreen(
                            serviceName: service?.localized(lang),
                            initialTrade: category == null
                                ? null
                                : catalogTrades(
                                    category.id,
                                    service?.id,
                                  ).firstOrNull,
                            serviceId: service?.id,
                            initialAddress: widget.location,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              for (final p in people)
                ListTile(
                  key: ValueKey('listing-${p.id}'),
                  contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  leading: ProviderPortrait(p),
                  title: Text(p.name),
                  subtitle: Text(
                    '${p.accountType == ProfessionalAccountType.serviceProviderCompany ? l.filterCompany : l.filterIndividual} · ${discoverySpecialization(p, data.categories, query: q, category: category, service: service)}\n${ServiceArea.resolve(widget.location)?.city ?? ''} · ★ ${p.rating?.toStringAsFixed(1) ?? '—'} (${p.reviewCount ?? 0})',
                  ),
                  trailing: SaveProvider(
                    p,
                    key: ValueKey('${p.id}-$visit'),
                    isGuest: widget.isGuest,
                  ),
                  onTap: () async {
                    dismissSearch();
                    remember(q);
                    await Navigator.push(
                      c,
                      MaterialPageRoute(
                        builder: (_) => TechnicianProfileScreen(
                          technicianId: p.id,
                          isGuest: widget.isGuest,
                          selectedService: service?.localized(lang),
                          selectedServiceId: service?.id,
                          location: widget.location,
                        ),
                      ),
                    );
                    if (mounted) setState(() => visit++);
                  },
                ),
            ],
            if (widget.allCategories && cats.isEmpty)
              DiscoveryMessage(l.noCategoryFoundTitle),
          ];
          return ListView.builder(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            itemCount: widgets.length,
            itemBuilder: (_, i) => widgets[i],
          );
        },
      ),
    );
  }
}

// Existing named constructors retained for callers outside the dashboard.
class ServiceCategoryDetailScreen extends StatelessWidget {
  const ServiceCategoryDetailScreen({
    super.key,
    this.categoryId,
    this.categoryName,
    this.isGuest = false,
  });
  final String? categoryId, categoryName;
  final bool isGuest;
  @override
  Widget build(BuildContext c) {
    final id = categoryId ?? _categoryIdForName(categoryName);
    return CustomerExploreScreen(categoryId: id, isGuest: isGuest);
  }

  String? _categoryIdForName(String? name) => switch (name?.toLowerCase()) {
    'plumbing & sanitary' => 'plumbing',
    'electrical & wiring' => 'electrical',
    'appliance repair' => 'appliance-repair',
    'ac & cooling' => 'ac-cooling',
    'painting & finishing' => 'painting',
    'carpentry & furniture' => 'carpentry',
    'it & networking' => 'it-networking',
    _ => null,
  };
}

class TechnicianSearchResultsScreen extends StatelessWidget {
  const TechnicianSearchResultsScreen({
    super.key,
    this.query,
    this.location,
    this.account,
    this.isGuest = false,
  });
  final String? query;
  final String? location;
  final DemoAccount? account;
  final bool isGuest;
  @override
  Widget build(BuildContext c) => CustomerExploreScreen(
    initialQuery: query ?? '',
    location: location,
    account: account,
    resultsOnly: true,
    isGuest: isGuest,
  );
}
